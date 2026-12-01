SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';


USE Bronze;

-- =============================================
-- Load CRM Tables
-- =============================================

-- 1. Load CRM Customer Information
TRUNCATE TABLE crm_cust_info;

LOAD DATA LOCAL INFILE
'C:/Users/virat/Downloads/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/cust_info.csv'
INTO TABLE crm_cust_info
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 2. Load CRM Product Information
TRUNCATE TABLE crm_prd_info;

LOAD DATA LOCAL INFILE
'C:/Users/virat/Downloads/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/prd_info.csv'
INTO TABLE crm_prd_info
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 3. Load CRM Sales Details
TRUNCATE TABLE crm_sales_details;

LOAD DATA LOCAL INFILE
'C:/Users/virat/Downloads/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/sales_details.csv'
INTO TABLE crm_sales_details
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- =============================================
-- Load ERP Tables
-- =============================================

-- 4. Load ERP Customer Information
TRUNCATE TABLE erp_cust_az12;

LOAD DATA LOCAL INFILE
'C:/Users/virat/Downloads/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/CUST_AZ12.csv'
INTO TABLE erp_cust_az12
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 5. Load ERP Location Information
TRUNCATE TABLE erp_loc_a101;

LOAD DATA LOCAL INFILE
'C:/Users/virat/Downloads/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/LOC_A101.csv'
INTO TABLE erp_loc_a101
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


-- 6. Load ERP Product Category Information
TRUNCATE TABLE erp_px_cat_g1v2;

LOAD DATA LOCAL INFILE
'C:/Users/virat/Downloads/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/PX_CAT_G1V2.csv'
INTO TABLE erp_px_cat_g1v2
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;


SELECT 'Bronze loading completed' AS status;
