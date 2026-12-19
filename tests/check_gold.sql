
/*
=========================================================
GOLD LAYER - QUALITY CHECKS
=========================================================
Purpose:
    Validate Gold views:
        1. Gold.dim_customers
        2. Gold.dim_products
        3. Gold.fact_sales

Database: MySQL 8.0.45
=========================================================
*/

USE Gold;


/*
=========================================================
1. DIMENSION: CUSTOMER
=========================================================
*/

-- Check total number of customers
SELECT
    COUNT(*) AS total_customers
FROM Gold.dim_customers;


-- Check duplicate customer IDs
SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM Gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- Check NULL values in important customer columns
SELECT
    SUM(CASE WHEN customer_key IS NULL THEN 1 ELSE 0 END) AS null_customer_key,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN first_name IS NULL THEN 1 ELSE 0 END) AS null_first_name,
    SUM(CASE WHEN last_name IS NULL THEN 1 ELSE 0 END) AS null_last_name
FROM Gold.dim_customers;


-- Check gender values
SELECT
    gender,
    COUNT(*) AS total_customers
FROM Gold.dim_customers
GROUP BY gender;


-- Check marital status values
SELECT
    marital_status,
    COUNT(*) AS total_customers
FROM Gold.dim_customers
GROUP BY marital_status;


-- Check missing birthdates
SELECT
    COUNT(*) AS missing_birthdates
FROM Gold.dim_customers
WHERE birthdate IS NULL;


-- Check missing countries
SELECT
    COUNT(*) AS missing_countries
FROM Gold.dim_customers
WHERE country IS NULL OR country = 'n/a';


/*
=========================================================
2. DIMENSION: PRODUCTS
=========================================================
*/

-- Check total number of current products
SELECT
    COUNT(*) AS total_products
FROM Gold.dim_products;


-- Check duplicate product IDs
SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM Gold.dim_products
GROUP BY product_id
HAVING COUNT(*) > 1;


-- Check NULL values in important product columns
SELECT
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END) AS null_product_key,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS null_product_id,
    SUM(CASE WHEN product_number IS NULL THEN 1 ELSE 0 END) AS null_product_number,
    SUM(CASE WHEN product_name IS NULL THEN 1 ELSE 0 END) AS null_product_name
FROM Gold.dim_products;


-- Check product category distribution
SELECT
    category,
    COUNT(*) AS total_products
FROM Gold.dim_products
GROUP BY category
ORDER BY total_products DESC;


-- Check product line distribution
SELECT
    product_line,
    COUNT(*) AS total_products
FROM Gold.dim_products
GROUP BY product_line;


-- Check products with missing category information
SELECT
    COUNT(*) AS products_without_category
FROM Gold.dim_products
WHERE category IS NULL;


/*
=========================================================
3. FACT: SALES
=========================================================
*/

-- Check total number of sales records
SELECT
    COUNT(*) AS total_sales_records
FROM Gold.fact_sales;


-- Check duplicate sales records at the order-product-customer grain
SELECT
    order_number,
    product_key,
    customer_key,
    COUNT(*) AS duplicate_count
FROM Gold.fact_sales
GROUP BY
    order_number,
    product_key,
    customer_key
HAVING COUNT(*) > 1;


-- Check NULL values in important fact columns
SELECT
    SUM(CASE WHEN order_number IS NULL THEN 1 ELSE 0 END) AS null_order_number,
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END) AS null_product_key,
    SUM(CASE WHEN customer_key IS NULL THEN 1 ELSE 0 END) AS null_customer_key
FROM Gold.fact_sales;


-- Check missing dimension keys
SELECT
    SUM(CASE WHEN product_key IS NULL THEN 1 ELSE 0 END) AS missing_product_keys,
    SUM(CASE WHEN customer_key IS NULL THEN 1 ELSE 0 END) AS missing_customer_keys
FROM Gold.fact_sales;


-- Check missing order dates
SELECT
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS missing_order_dates,
    SUM(CASE WHEN shipping_date IS NULL THEN 1 ELSE 0 END) AS missing_shipping_dates,
    SUM(CASE WHEN due_date IS NULL THEN 1 ELSE 0 END) AS missing_due_dates
FROM Gold.fact_sales;


-- Check sales measures
SELECT
    MIN(sales_amount) AS minimum_sales,
    MAX(sales_amount) AS maximum_sales,
    SUM(sales_amount) AS total_sales,
    AVG(sales_amount) AS average_sales,
    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price
FROM Gold.fact_sales;


-- Check negative or zero sales measures
SELECT
    SUM(CASE WHEN sales_amount < 0 THEN 1 ELSE 0 END) AS negative_sales,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS invalid_quantity,
    SUM(CASE WHEN price < 0 THEN 1 ELSE 0 END) AS negative_price
FROM Gold.fact_sales;


/*
=========================================================
4. REFERENTIAL INTEGRITY
=========================================================
*/

-- Check sales records without a matching customer
SELECT
    COUNT(*) AS unmatched_customer_records
FROM Silver.crm_sales_details s
LEFT JOIN Gold.dim_customers c
    ON s.sls_cust_id = c.customer_id
WHERE c.customer_key IS NULL;


-- Check sales records without a matching product
SELECT
    COUNT(*) AS unmatched_product_records
FROM Silver.crm_sales_details s
LEFT JOIN Gold.dim_products p
    ON s.sls_prd_key = p.product_number
WHERE p.product_key IS NULL;


-- Check products without a matching category
SELECT
    COUNT(*) AS unmatched_product_categories
FROM Silver.crm_prd_info p
LEFT JOIN Silver.erp_px_cat_g1v2 c
    ON p.cat_id = c.id
WHERE p.prd_end_dt IS NULL
  AND c.id IS NULL;


/*
=========================================================
5. FACT TABLE DATE VALIDATION
=========================================================
*/

-- Check whether shipping date is before order date
SELECT
    COUNT(*) AS shipping_before_order
FROM Gold.fact_sales
WHERE shipping_date < order_date;


-- Check whether due date is before order date
SELECT
    COUNT(*) AS due_date_before_order
FROM Gold.fact_sales
WHERE due_date < order_date;


/*
=========================================================
6. FINAL ROW COUNT COMPARISON
=========================================================
*/

-- Compare Silver sales count with Gold fact count
SELECT
    (SELECT COUNT(*)
     FROM Silver.crm_sales_details) AS silver_sales_count,

    (SELECT COUNT(*)
     FROM Gold.fact_sales) AS gold_sales_count;


-- Compare Silver customer count with Gold customer count
SELECT
    (SELECT COUNT(*)
     FROM Silver.crm_cust_info) AS silver_customer_count,

    (SELECT COUNT(*)
     FROM Gold.dim_customers) AS gold_customer_count;


-- Compare current Silver products with Gold products
SELECT
    (SELECT COUNT(*)
     FROM Silver.crm_prd_info
     WHERE prd_end_dt IS NULL) AS silver_current_products,

    (SELECT COUNT(*)
     FROM Gold.dim_products) AS gold_product_count;


/*
=========================================================
END OF GOLD QUALITY CHECKS
=========================================================
*/
