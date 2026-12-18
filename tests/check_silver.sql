
/*
=============================================================================
    SILVER LAYER - DATA VALIDATION
    Project: SQL Data Warehouse
    Database: MySQL 8.0.45

    Purpose:
    Validate record counts, duplicates, NULL values,
    data quality and Bronze-Silver consistency.
=============================================================================
*/


-- ============================================================
-- 1. ROW COUNT VALIDATION
-- ============================================================

SELECT 'crm_cust_info' AS table_name, COUNT(*) AS total_records
FROM Silver.crm_cust_info

UNION ALL

SELECT 'crm_prd_info', COUNT(*)
FROM Silver.crm_prd_info

UNION ALL

SELECT 'crm_sales_details', COUNT(*)
FROM Silver.crm_sales_details

UNION ALL

SELECT 'erp_cust_az12', COUNT(*)
FROM Silver.erp_cust_az12

UNION ALL

SELECT 'erp_loc_a101', COUNT(*)
FROM Silver.erp_loc_a101

UNION ALL

SELECT 'erp_px_cat_g1v2', COUNT(*)
FROM Silver.erp_px_cat_g1v2;


-- ============================================================
-- 2. DUPLICATE VALIDATION
-- ============================================================

-- Table 1: Customer ID

SELECT cst_id, COUNT(*) AS duplicate_count
FROM Silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;


-- Table 2: Product ID

SELECT prd_id, COUNT(*) AS duplicate_count
FROM Silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1;


-- Table 3: Sales combination

SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    COUNT(*) AS duplicate_count
FROM Silver.crm_sales_details
GROUP BY sls_ord_num, sls_prd_key, sls_cust_id
HAVING COUNT(*) > 1;


-- Table 4: ERP Customer ID

SELECT cid, COUNT(*) AS duplicate_count
FROM Silver.erp_cust_az12
GROUP BY cid
HAVING COUNT(*) > 1;


-- Table 5: ERP Location Customer ID

SELECT cid, COUNT(*) AS duplicate_count
FROM Silver.erp_loc_a101
GROUP BY cid
HAVING COUNT(*) > 1;


-- Table 6: Product Category ID

SELECT id, COUNT(*) AS duplicate_count
FROM Silver.erp_px_cat_g1v2
GROUP BY id
HAVING COUNT(*) > 1;


-- ============================================================
-- 3. NULL VALUE VALIDATION
-- ============================================================

-- Table 1

SELECT *
FROM Silver.crm_cust_info
WHERE cst_id IS NULL
   OR cst_key IS NULL;


-- Table 2

SELECT *
FROM Silver.crm_prd_info
WHERE prd_id IS NULL
   OR prd_key IS NULL;


-- Table 3

SELECT *
FROM Silver.crm_sales_details
WHERE sls_ord_num IS NULL
   OR sls_prd_key IS NULL
   OR sls_cust_id IS NULL;


-- Table 4

SELECT *
FROM Silver.erp_cust_az12
WHERE cid IS NULL;


-- Table 5

SELECT *
FROM Silver.erp_loc_a101
WHERE cid IS NULL;


-- Table 6

SELECT *
FROM Silver.erp_px_cat_g1v2
WHERE id IS NULL
   OR cat IS NULL
   OR subcat IS NULL
   OR maintenance IS NULL;


-- ============================================================
-- 4. DATA QUALITY VALIDATION
-- ============================================================

-- Check future birth dates

SELECT *
FROM Silver.erp_cust_az12
WHERE bdate > CURRENT_DATE();


-- Check standardized gender values

SELECT DISTINCT gen
FROM Silver.erp_cust_az12;


-- Check standardized marital status

SELECT DISTINCT cst_marital_status
FROM Silver.crm_cust_info;


-- Check standardized customer gender

SELECT DISTINCT cst_gndr
FROM Silver.crm_cust_info;


-- Check standardized product lines

SELECT DISTINCT prd_line
FROM Silver.crm_prd_info;


-- Check country values

SELECT DISTINCT cntry
FROM Silver.erp_loc_a101;


-- ============================================================
-- 5. BRONZE VS SILVER ROW COUNT COMPARISON
-- ============================================================

SELECT
    'crm_cust_info' AS table_name,
    (SELECT COUNT(*) FROM Bronze.crm_cust_info) AS bronze_count,
    (SELECT COUNT(*) FROM Silver.crm_cust_info) AS silver_count

UNION ALL

SELECT
    'crm_prd_info',
    (SELECT COUNT(*) FROM Bronze.crm_prd_info),
    (SELECT COUNT(*) FROM Silver.crm_prd_info)

UNION ALL

SELECT
    'crm_sales_details',
    (SELECT COUNT(*) FROM Bronze.crm_sales_details),
    (SELECT COUNT(*) FROM Silver.crm_sales_details)

UNION ALL

SELECT
    'erp_cust_az12',
    (SELECT COUNT(*) FROM Bronze.erp_cust_az12),
    (SELECT COUNT(*) FROM Silver.erp_cust_az12)

UNION ALL

SELECT
    'erp_loc_a101',
    (SELECT COUNT(*) FROM Bronze.erp_loc_a101),
    (SELECT COUNT(*) FROM Silver.erp_loc_a101)

UNION ALL

SELECT
    'erp_px_cat_g1v2',
    (SELECT COUNT(*) FROM Bronze.erp_px_cat_g1v2),
    (SELECT COUNT(*) FROM Silver.erp_px_cat_g1v2);


-- ============================================================
-- END OF SILVER DATA VALIDATION
-- ============================================================
