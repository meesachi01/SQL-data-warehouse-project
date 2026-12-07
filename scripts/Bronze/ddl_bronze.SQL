/*
================================================================================
DDL Script: Create Bronze Tables
================================================================================
Script Purpose:
    This script creates tables in the 'bronze' schema.

    If a Bronze table already exists, it will be dropped and recreated.
    Run this script to re-define the DDL structure of the Bronze tables.

IMPORTANT:
    Dropping and recreating tables permanently deletes all data currently
    stored in those tables. Back up or reload the data after running this script.

Platform: Azure SQL Database
================================================================================
/*
================================================================================
2. DROP EXISTING BRONZE TABLES
================================================================================
*/

-- Drop CRM tables if they already exist
DROP TABLE IF EXISTS bronze.crm_cust_info;
DROP TABLE IF EXISTS bronze.crm_prd_info;
DROP TABLE IF EXISTS bronze.crm_sales_details;

-- Drop ERP tables if they already exist
DROP TABLE IF EXISTS bronze.erp_loc_a101;
DROP TABLE IF EXISTS bronze.erp_cust_az12;
DROP TABLE IF EXISTS bronze.erp_px_cat_g1v2;
GO


/*
================================================================================
3. CREATE CRM TABLES
================================================================================
*/

-- CRM Customer Information
CREATE TABLE bronze.crm_cust_info
(
    cst_id              INT,
    cst_key             NVARCHAR(50),
    cst_firstname       NVARCHAR(50),
    cst_lastname        NVARCHAR(50),
    cst_material_status NVARCHAR(50),
    cst_gndr            NVARCHAR(50),
    cst_create_date     DATE
);
GO


-- CRM Product Information
CREATE TABLE bronze.crm_prd_info
(
    prd_id          INT,
    prd_key         NVARCHAR(50),
    prd_nm          NVARCHAR(50),
    prd_cost        INT,
    prd_line        NVARCHAR(50),
    prd_start_dt    DATETIME,
    prd_end_dt      DATETIME
);
GO


-- CRM Sales Details
CREATE TABLE bronze.crm_sales_details
(
    sls_ord_num     NVARCHAR(50),
    sls_prd_key     NVARCHAR(50),
    sls_cust_id     INT,
    sls_order_dt    INT,
    sls_ship_dt     INT,
    sls_due_dt      INT,
    sls_sales       INT,
    sls_quantity    INT,
    sls_price       INT
);
GO


/*
================================================================================
4. CREATE ERP TABLES
================================================================================
*/

-- ERP Location Information
CREATE TABLE bronze.erp_loc_a101
(
    cid     NVARCHAR(50),
    cntry   NVARCHAR(50)
);
GO


-- ERP Customer Information
CREATE TABLE bronze.erp_cust_az12
(
    cid     NVARCHAR(50),
    bdate   DATE,
    gen     NVARCHAR(50)
);
GO


-- ERP Product Category Information
CREATE TABLE bronze.erp_px_cat_g1v2
(
    id              NVARCHAR(50),
    cat             NVARCHAR(50),
    subcat          NVARCHAR(50),
    maintenance     NVARCHAR(50)
);
GO


/*
================================================================================
5. VERIFY BRONZE TABLES
================================================================================
*/

SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
WHERE s.name = 'bronze'
ORDER BY t.name;
GO
