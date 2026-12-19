
/*
===============================================================================
Gold Layer - Dimension and Fact Views
===============================================================================
Purpose:
    Create business-ready views for the Gold Layer using a Star Schema.

Objects:
    1. Gold.dim_customers
    2. Gold.dim_products
    3. Gold.fact_sales

Source:
    Silver Layer

Database:
    MySQL 8.0.45
===============================================================================
*/

USE Gold;

-- =============================================================================
-- 1. CREATE CUSTOMER DIMENSION
-- =============================================================================

CREATE OR REPLACE VIEW Gold.dim_customers AS
SELECT
    ROW_NUMBER() OVER (ORDER BY c.cst_id) AS customer_key,
    c.cst_id AS customer_id,
    c.cst_key AS customer_number,
    c.cst_firstname AS first_name,
    c.cst_lastname AS last_name,
    c.cst_marital_status AS marital_status,

    CASE
        WHEN c.cst_gndr != 'n/a'
            THEN c.cst_gndr
        ELSE COALESCE(a.gen, 'n/a')
    END AS gender,

    a.bdate AS birthdate,
    l.cntry AS country,
    c.cst_create_date AS create_date

FROM Silver.crm_cust_info c

LEFT JOIN Silver.erp_cust_az12 a
    ON c.cst_key = a.cid

LEFT JOIN Silver.erp_loc_a101 l
    ON c.cst_key = l.cid;


-- =============================================================================
-- 2. CREATE PRODUCT DIMENSION
-- =============================================================================

CREATE OR REPLACE VIEW Gold.dim_products AS
SELECT
    ROW_NUMBER() OVER (
        ORDER BY pn.prd_start_dt, pn.prd_key
    ) AS product_key,

    pn.prd_id AS product_id,
    pn.prd_key AS product_number,
    pn.prd_nm AS product_name,
    pn.cat_id AS category_id,
    pc.cat AS category,
    pc.subcat AS subcategory,
    pc.maintenance,
    pn.prd_cost AS cost,
    pn.prd_line AS product_line,
    pn.prd_start_dt AS start_date

FROM Silver.crm_prd_info pn

LEFT JOIN Silver.erp_px_cat_g1v2 pc
    ON pn.cat_id = pc.id

WHERE pn.prd_end_dt IS NULL;


-- =============================================================================
-- 3. CREATE SALES FACT VIEW
-- =============================================================================

CREATE OR REPLACE VIEW Gold.fact_sales AS
SELECT
    s.sls_ord_num AS order_number,
    p.product_key,
    c.customer_key,
    s.sls_order_dt AS order_date,
    s.sls_ship_dt AS shipping_date,
    s.sls_due_dt AS due_date,
    s.sls_sales AS sales_amount,
    s.sls_quantity AS quantity,
    s.sls_price AS price

FROM Silver.crm_sales_details s

LEFT JOIN Gold.dim_products p
    ON s.sls_prd_key = p.product_number

LEFT JOIN Gold.dim_customers c
    ON s.sls_cust_id = c.customer_id;


-- =============================================================================
-- END OF GOLD LAYER
-- =============================================================================
