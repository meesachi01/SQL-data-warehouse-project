
/*
================================================================================
DDL Script: Create Silver Tables
================================================================================
Script Purpose:
    This script creates tables in the 'silver' schema for CRM and ERP data.

    Existing Silver tables are dropped and recreated to redefine their
    structure.

IMPORTANT:
    Dropping existing Silver tables permanently deletes their data.
    Run this script before loading and transforming data from the Bronze layer.

Platform: Azure SQL Database
================================================================================
*/


/*
================================================================================
1. CREATE SILVER SCHEMA
================================================================================
*/

IF SCHEMA_ID('silver') IS NULL
BEGIN
    EXEC('CREATE SCHEMA silver');
END;
GO


/*
================================================================================
2. CREATE CRM TABLES
================================================================================
*/


-- Drop and recreate CRM Customer Information
DROP TABLE IF EXISTS silver.crm_cust_info;
GO

CREATE TABLE silver.crm_cust_info
(
    cst_id              INT,
    cst_key             NVARCHAR(50),
    cst_firstname       NVARCHAR(50),
    cst_lastname        NVARCHAR(50),
    cst_marital_status  NVARCHAR(50),
    cst_gndr            NVARCHAR(50),
    cst_create_date     DATE,
    dwh_create_date DATETIME2(0) DEFAULT GETDATE()
);
GO


-- Drop and recreate CRM Product Information
DROP TABLE IF EXISTS silver.crm_prd_info;
GO

CREATE TABLE silver.crm_prd_info
(
    prd_id          INT,
    cat_id          NVARCHAR(50),
    prd_key         NVARCHAR(50),
    prd_nm          NVARCHAR(50),
    prd_cost        INT,
    prd_line        NVARCHAR(50),
    prd_start_dt    DATE,
    prd_end_dt      DATE,
    dwh_create_date DATETIME2(0) DEFAULT GETDATE()
);
GO


-- Drop and recreate CRM Sales Details
DROP TABLE IF EXISTS silver.crm_sales_details;
GO

CREATE TABLE silver.crm_sales_details
(
    sls_ord_num     NVARCHAR(50),
    sls_prd_key     NVARCHAR(50),
    sls_cust_id     INT,
    sls_order_dt    DATE,
    sls_ship_dt     DATE,
    sls_due_dt      DATE,
    sls_sales       INT,
    sls_quantity    INT,
    sls_price       INT,
    dwh_create_date DATETIME2(0) DEFAULT GETDATE()
);
GO


/*
================================================================================
3. CREATE ERP TABLES
================================================================================
*/


-- Drop and recreate ERP Location Information
DROP TABLE IF EXISTS silver.erp_loc_a101;
GO

CREATE TABLE silver.erp_loc_a101
(
    cid     NVARCHAR(50),
    cntry   NVARCHAR(50),
    dwh_create_date DATETIME2(0) DEFAULT GETDATE()
);
GO


-- Drop and recreate ERP Customer Information
DROP TABLE IF EXISTS silver.erp_cust_az12;
GO

CREATE TABLE silver.erp_cust_az12
(
    cid     NVARCHAR(50),
    bdate   DATE,
    gen     NVARCHAR(50),
    dwh_create_date DATETIME2(0) DEFAULT GETDATE()
);
GO


-- Drop and recreate ERP Product Category Information
DROP TABLE IF EXISTS silver.erp_px_cat_g1v2;
GO

CREATE TABLE silver.erp_px_cat_g1v2
(
    id              NVARCHAR(50),
    cat             NVARCHAR(50),
    subcat          NVARCHAR(50),
    maintenance     NVARCHAR(50),
    dwh_create_date DATETIME2(0) DEFAULT GETDATE()
);
GO


/*
================================================================================
4. VERIFY SILVER TABLES
================================================================================
*/

SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
WHERE s.name = 'silver'
ORDER BY t.name;
GO
