
/*
=============================================================================
    SILVER LAYER - DATA LOADING AND TRANSFORMATION
    Project: SQL Data Warehouse
    Database: MySQL 8.0.45

    Source Layer : Bronze
    Target Layer : Silver

    Purpose:
    Clean, standardize and load data from Bronze into Silver.

    Tables:
    1. crm_cust_info
    2. crm_prd_info
    3. crm_sales_details
    4. erp_cust_az12
    5. erp_loc_a101
    6. erp_px_cat_g1v2

=============================================================================
*/


-- =========================================================================
-- TABLE 1: CRM CUSTOMER INFORMATION
-- =========================================================================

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

    -- Remove unwanted spaces
    TRIM(cst_firstname) AS cst_firstname,
    TRIM(cst_lastname) AS cst_lastname,

    -- Standardize marital status
    CASE
        WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
        WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
        ELSE 'n/a'
    END AS cst_marital_status,

    -- Standardize gender
    CASE
        WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
        WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
        ELSE 'n/a'
    END AS cst_gndr,

    cst_create_date

FROM
(
    -- Identify the latest record for each customer
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY cst_id
            ORDER BY cst_create_date DESC
        ) AS flag_last
    FROM Bronze.crm_cust_info
    WHERE cst_id IS NOT NULL
      AND cst_id <> 0
) AS t

-- Keep only the latest customer record
WHERE flag_last = 1;


-- =========================================================================
-- TABLE 2: CRM PRODUCT INFORMATION
-- =========================================================================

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

    -- Extract and standardize category ID
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,

    -- Extract product key
    SUBSTRING(prd_key, 7) AS prd_key,

    prd_nm,

    -- Replace NULL product cost with zero
    IFNULL(prd_cost, 0) AS prd_cost,

    -- Standardize product line
    CASE
        WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
        WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
        WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
        WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
        ELSE 'n/a'
    END AS prd_line,

    -- Convert start date to DATE
    CAST(prd_start_dt AS DATE) AS prd_start_dt,

    -- Calculate end date using the next product start date
    CAST(
        DATE_SUB(
            LEAD(prd_start_dt) OVER (
                PARTITION BY prd_key
                ORDER BY prd_start_dt
            ),
            INTERVAL 1 DAY
        ) AS DATE
    ) AS prd_end_dt

FROM Bronze.crm_prd_info;


-- =========================================================================
-- TABLE 3: CRM SALES DETAILS
-- =========================================================================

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

    -- Convert order date from YYYYMMDD to DATE
    CASE
        WHEN LENGTH(CAST(sls_order_dt AS CHAR)) = 8
        THEN STR_TO_DATE(
            CAST(sls_order_dt AS CHAR), '%Y%m%d'
        )
        ELSE NULL
    END AS sls_order_dt,

    -- Convert shipping date
    CASE
        WHEN LENGTH(CAST(sls_ship_dt AS CHAR)) = 8
        THEN STR_TO_DATE(
            CAST(sls_ship_dt AS CHAR), '%Y%m%d'
        )
        ELSE NULL
    END AS sls_ship_dt,

    -- Convert due date
    CASE
        WHEN LENGTH(CAST(sls_due_dt AS CHAR)) = 8
        THEN STR_TO_DATE(
            CAST(sls_due_dt AS CHAR), '%Y%m%d'
        )
        ELSE NULL
    END AS sls_due_dt,

    -- Correct sales amount
    CASE
        WHEN sls_sales IS NULL
          OR sls_sales <= 0
          OR sls_sales != sls_quantity * ABS(sls_price)
        THEN sls_quantity * ABS(sls_price)
        ELSE sls_sales
    END AS sls_sales,

    sls_quantity,

    -- Correct price
    CASE
        WHEN sls_price IS NULL OR sls_price <= 0
        THEN sls_sales / NULLIF(sls_quantity, 0)
        ELSE sls_price
    END AS sls_price

FROM Bronze.crm_sales_details;


-- =========================================================================
-- TABLE 4: ERP CUSTOMER INFORMATION
-- =========================================================================

TRUNCATE TABLE Silver.erp_cust_az12;

INSERT INTO Silver.erp_cust_az12
(
    cid,
    bdate,
    gen
)
SELECT

    -- Remove NAS prefix from customer ID
    CASE
        WHEN cid LIKE 'NAS%'
        THEN SUBSTRING(cid, 4, LENGTH(cid))
        ELSE cid
    END AS cid,

    -- Remove future birth dates
    CASE
        WHEN bdate > CURRENT_DATE() THEN NULL
        ELSE bdate
    END AS bdate,

    -- Standardize gender
    CASE
        WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
        WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
        ELSE 'n/a'
    END AS gen

FROM Bronze.erp_cust_az12;


-- =========================================================================
-- TABLE 5: ERP CUSTOMER LOCATION
-- =========================================================================

TRUNCATE TABLE Silver.erp_loc_a101;

INSERT INTO Silver.erp_loc_a101
(
    cid,
    cntry
)
SELECT

    -- Remove hyphens from customer ID
    REPLACE(cid, '-', '') AS cid,

    -- Standardize country names
    CASE
        WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
        ELSE TRIM(cntry)
    END AS cntry

FROM Bronze.erp_loc_a101;


-- =========================================================================
-- TABLE 6: ERP PRODUCT CATEGORY
-- =========================================================================

-- No transformations required because source data is already clean.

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


-- =========================================================================
-- END OF SILVER LAYER DATA LOADING
-- =========================================================================
