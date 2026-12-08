
/*
================================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
================================================================================

Script Purpose:
    This stored procedure loads cleaned and transformed data from the 'bronze'
    schema into the 'silver' schema.

    It performs the following actions:

    - Truncates the Silver tables before loading data.
    - Removes duplicate customer records.
    - Trims unwanted spaces from text columns.
    - Standardises marital status, gender and country values.
    - Derives product category IDs from product keys.
    - Converts integer dates into proper DATE values.
    - Handles invalid dates and missing numeric values.
    - Tracks the loading duration for each table.
    - Reports errors if the loading process fails.

Prerequisites:
    1. Bronze tables must already exist and contain data.
    2. Silver tables must already exist.
    3. Silver table structures must match the INSERT statements below.

Parameters:
    None.

Usage Example:
    EXEC silver.load_silver;

Platform: Azure SQL Database
================================================================================
*/


CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @start_time       DATETIME2(0),
        @end_time         DATETIME2(0),
        @batch_start_time DATETIME2(0),
        @batch_end_time   DATETIME2(0);

    BEGIN TRY

        SET @batch_start_time = SYSDATETIME();

        PRINT '================================================';
        PRINT 'Loading Silver Layer';
        PRINT '================================================';

        BEGIN TRANSACTION;


        /*
        =========================================================
        1. LOAD CRM TABLES
        =========================================================
        */

        PRINT '------------------------------------------------';
        PRINT 'Loading CRM Tables';
        PRINT '------------------------------------------------';


        -- CRM Customer Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: silver.crm_cust_info';
        TRUNCATE TABLE silver.crm_cust_info;

        PRINT '>> Inserting Data Into: silver.crm_cust_info';

        INSERT INTO silver.crm_cust_info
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
                WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
                WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
                ELSE 'n/a'
            END,
            CASE
                WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
                WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
                ELSE 'n/a'
            END,
            cst_create_date
        FROM
        (
            SELECT *,
                ROW_NUMBER() OVER
                (
                    PARTITION BY cst_id
                    ORDER BY cst_create_date DESC
                ) AS flag_last
            FROM bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        ) AS ranked
        WHERE flag_last = 1;

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- CRM Product Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: silver.crm_prd_info';
        TRUNCATE TABLE silver.crm_prd_info;

        PRINT '>> Inserting Data Into: silver.crm_prd_info';

        INSERT INTO silver.crm_prd_info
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
            REPLACE(LEFT(prd_key, 5), '-', '_') AS cat_id,
            SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
            TRIM(prd_nm),
            ISNULL(prd_cost, 0),
            CASE
                WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
                WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
                WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
                WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
                ELSE 'n/a'
            END,
            CAST(prd_start_dt AS DATE),
            CAST(
                DATEADD(
                    DAY,
                    -1,
                    LEAD(prd_start_dt) OVER
                    (
                        PARTITION BY prd_key
                        ORDER BY prd_start_dt
                    )
                ) AS DATE
            )
        FROM bronze.crm_prd_info;

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- CRM Sales Details
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: silver.crm_sales_details';
        TRUNCATE TABLE silver.crm_sales_details;

        PRINT '>> Inserting Data Into: silver.crm_sales_details';

        INSERT INTO silver.crm_sales_details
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
                WHEN sls_order_dt IS NULL
                     OR sls_order_dt = 0
                     OR LEN(CAST(sls_order_dt AS VARCHAR(8))) <> 8
                    THEN NULL
                ELSE TRY_CONVERT(DATE, CAST(sls_order_dt AS CHAR(8)), 112)
            END,

            CASE
                WHEN sls_ship_dt IS NULL
                     OR sls_ship_dt = 0
                     OR LEN(CAST(sls_ship_dt AS VARCHAR(8))) <> 8
                    THEN NULL
                ELSE TRY_CONVERT(DATE, CAST(sls_ship_dt AS CHAR(8)), 112)
            END,

            CASE
                WHEN sls_due_dt IS NULL
                     OR sls_due_dt = 0
                     OR LEN(CAST(sls_due_dt AS VARCHAR(8))) <> 8
                    THEN NULL
                ELSE TRY_CONVERT(DATE, CAST(sls_due_dt AS CHAR(8)), 112)
            END,

            CASE
                WHEN sls_sales IS NULL
                     OR sls_sales <= 0
                     OR sls_sales <> sls_price * sls_quantity
                    THEN sls_price * sls_quantity
                ELSE sls_sales
            END,

            sls_quantity,

            CASE
                WHEN sls_price IS NULL OR sls_price <= 0
                    THEN sls_sales / NULLIF(sls_quantity, 0)
                ELSE sls_price
            END

        FROM bronze.crm_sales_details;

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        /*
        =========================================================
        2. LOAD ERP TABLES
        =========================================================
        */

        PRINT '------------------------------------------------';
        PRINT 'Loading ERP Tables';
        PRINT '------------------------------------------------';


        -- ERP Location Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: silver.erp_loc_a101';
        TRUNCATE TABLE silver.erp_loc_a101;

        PRINT '>> Inserting Data Into: silver.erp_loc_a101';

        INSERT INTO silver.erp_loc_a101
        (
            cid,
            cntry
        )
        SELECT
            REPLACE(TRIM(cid), '-', '') AS cid,
            CASE
                WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
                WHEN TRIM(cntry) = 'DE' THEN 'Germany'
                WHEN TRIM(cntry) = ''
                     OR cntry IS NULL THEN 'n/a'
                ELSE TRIM(cntry)
            END
        FROM bronze.erp_loc_a101;

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- ERP Customer Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: silver.erp_cust_az12';
        TRUNCATE TABLE silver.erp_cust_az12;

        PRINT '>> Inserting Data Into: silver.erp_cust_az12';

        INSERT INTO silver.erp_cust_az12
        (
            cid,
            bdate,
            gen
        )
        SELECT
            CASE
                WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
                ELSE cid
            END,
            CASE
                WHEN bdate > CAST(GETDATE() AS DATE) THEN NULL
                ELSE bdate
            END,
            CASE
                WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
                WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
                ELSE 'n/a'
            END
        FROM bronze.erp_cust_az12;

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- ERP Product Category Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';
        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        PRINT '>> Inserting Data Into: silver.erp_px_cat_g1v2';

        INSERT INTO silver.erp_px_cat_g1v2
        (
            id,
            cat,
            subcat,
            maintenance
        )
        SELECT
            TRIM(id),
            TRIM(cat),
            TRIM(subcat),
            CASE
                WHEN UPPER(TRIM(maintenance)) = 'YES' THEN 'Yes'
                WHEN UPPER(TRIM(maintenance)) = 'NO' THEN 'No'
                ELSE 'n/a'
            END
        FROM bronze.erp_px_cat_g1v2;

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        /*
        =========================================================
        3. COMPLETE SILVER LAYER LOAD
        =========================================================
        */

        COMMIT TRANSACTION;

        SET @batch_end_time = SYSDATETIME();

        PRINT '================================================';
        PRINT 'Loading Silver Layer Completed Successfully';

        PRINT 'Total Load Duration: ' +
              CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time)
                   AS NVARCHAR(20)) +
              ' seconds';

        PRINT '================================================';

    END TRY

    BEGIN CATCH

        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        PRINT '================================================';
        PRINT 'ERROR OCCURRED DURING SILVER LAYER LOAD';

        PRINT 'Error Number: ' +
              CAST(ERROR_NUMBER() AS NVARCHAR(20));

        PRINT 'Error Message: ' + ERROR_MESSAGE();

        PRINT 'Error State: ' +
              CAST(ERROR_STATE() AS NVARCHAR(20));

        PRINT '================================================';

        THROW;

    END CATCH;

END;
GO


/*
================================================================================
EXECUTE STORED PROCEDURE
================================================================================

EXEC silver.load_silver;

================================================================================
*/
