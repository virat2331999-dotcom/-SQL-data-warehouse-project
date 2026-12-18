
USE Silver;

DELIMITER $$

CREATE PROCEDURE Silver.load_silver()
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;


    -- =============================================
    -- 1. CRM CUSTOMER INFORMATION
    -- =============================================

    TRUNCATE TABLE Silver.crm_cust_info;

    INSERT INTO Silver.crm_cust_info
    (
        cst_id,
        cst_key,
        cst_firstname,
        cst_lastname,
        cst_marital_status,
        cst_gndr,
        cst_create_date
    )
    SELECT
        cst_id,
        cst_key,
        TRIM(cst_firstname),
        TRIM(cst_lastname),

        CASE
            WHEN UPPER(TRIM(cst_marital_status)) = 'S'
                THEN 'Single'
            WHEN UPPER(TRIM(cst_marital_status)) = 'M'
                THEN 'Married'
            ELSE 'n/a'
        END,

        CASE
            WHEN UPPER(TRIM(cst_gndr)) = 'F'
                THEN 'Female'
            WHEN UPPER(TRIM(cst_gndr)) = 'M'
                THEN 'Male'
            ELSE 'n/a'
        END,

        cst_create_date

    FROM
    (
        SELECT *,
            ROW_NUMBER() OVER (
                PARTITION BY cst_id
                ORDER BY cst_create_date DESC
            ) AS flag_last
        FROM Bronze.crm_cust_info
        WHERE cst_id IS NOT NULL
          AND cst_id <> 0
    ) AS t
    WHERE flag_last = 1;


    -- =============================================
    -- 2. CRM PRODUCT INFORMATION
    -- =============================================

    TRUNCATE TABLE Silver.crm_prd_info;

    INSERT INTO Silver.crm_prd_info
    (
        prd_id,
        cat_id,
        prd_key,
        prd_nm,
        prd_cost,
        prd_line,
        prd_start_dt,
        prd_end_dt
    )
    SELECT
        prd_id,
        REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
        SUBSTRING(prd_key, 7) AS prd_key,
        prd_nm,
        IFNULL(prd_cost, 0) AS prd_cost,

        CASE
            WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
            WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
            WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
            WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
            ELSE 'n/a'
        END AS prd_line,

        CAST(prd_start_dt AS DATE) AS prd_start_dt,

        CAST(
            DATE_SUB(
                LEAD(prd_start_dt) OVER (
                    PARTITION BY SUBSTRING(prd_key, 7)
                    ORDER BY prd_start_dt
                ),
                INTERVAL 1 DAY
            ) AS DATE
        ) AS prd_end_dt

    FROM Bronze.crm_prd_info;


    -- =============================================
    -- 3. CRM SALES DETAILS
    -- =============================================

    TRUNCATE TABLE Silver.crm_sales_details;

    INSERT INTO Silver.crm_sales_details
    (
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,
        sls_order_dt,
        sls_ship_dt,
        sls_due_dt,
        sls_sales,
        sls_quantity,
        sls_price
    )
    SELECT
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,

        CASE
            WHEN sls_order_dt = 0 OR LENGTH(sls_order_dt) <> 8
                THEN NULL
            ELSE STR_TO_DATE(CAST(sls_order_dt AS CHAR), '%Y%m%d')
        END AS sls_order_dt,

        CASE
            WHEN sls_ship_dt = 0 OR LENGTH(sls_ship_dt) <> 8
                THEN NULL
            ELSE STR_TO_DATE(CAST(sls_ship_dt AS CHAR), '%Y%m%d')
        END AS sls_ship_dt,

        CASE
            WHEN sls_due_dt = 0 OR LENGTH(sls_due_dt) <> 8
                THEN NULL
            ELSE STR_TO_DATE(CAST(sls_due_dt AS CHAR), '%Y%m%d')
        END AS sls_due_dt,

        CASE
            WHEN sls_sales IS NULL
                 OR sls_sales <= 0
                 OR sls_sales != sls_quantity * ABS(sls_price)
            THEN sls_quantity * ABS(sls_price)
            ELSE sls_sales
        END AS sls_sales,

        sls_quantity,

        CASE
            WHEN sls_price IS NULL OR sls_price <= 0
            THEN sls_sales / NULLIF(sls_quantity, 0)
            ELSE sls_price
        END AS sls_price

    FROM Bronze.crm_sales_details;


    -- =============================================
    -- 4. ERP CUSTOMER AZ12
    -- =============================================

    TRUNCATE TABLE Silver.erp_cust_az12;

    INSERT INTO Silver.erp_cust_az12
    (
        cid,
        bdate,
        gen
    )
    SELECT
        CASE
            WHEN cid LIKE 'NAS%'
                THEN SUBSTRING(cid, 4)
            ELSE cid
        END AS cid,

        CASE
            WHEN bdate > CURRENT_DATE()
                THEN NULL
            ELSE bdate
        END AS bdate,

        CASE
            WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE')
                THEN 'Female'
            WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')
                THEN 'Male'
            ELSE 'n/a'
        END AS gen

    FROM Bronze.erp_cust_az12;


    -- =============================================
    -- 5. ERP LOCATION A101
    -- =============================================

    TRUNCATE TABLE Silver.erp_loc_a101;

    INSERT INTO Silver.erp_loc_a101
    (
        cid,
        cntry
    )
    SELECT
        REPLACE(cid, '-', '') AS cid,

        CASE
            WHEN TRIM(cntry) = 'DE'
                THEN 'Germany'
            WHEN TRIM(cntry) IN ('US', 'USA')
                THEN 'United States'
            WHEN TRIM(cntry) = '' OR cntry IS NULL
                THEN 'n/a'
            ELSE TRIM(cntry)
        END AS cntry

    FROM Bronze.erp_loc_a101;


    -- =============================================
    -- 6. ERP PRODUCT CATEGORY
    -- =============================================

    TRUNCATE TABLE Silver.erp_px_cat_g1v2;

    INSERT INTO Silver.erp_px_cat_g1v2
    (
        id,
        cat,
        subcat,
        maintenance
    )
    SELECT
        id,
        cat,
        subcat,
        maintenance

    FROM Bronze.erp_px_cat_g1v2;

END $$

DELIMITER ;
