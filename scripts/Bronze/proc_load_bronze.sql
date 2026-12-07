
/*
================================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
================================================================================

Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external
    CSV files stored in Azure Blob Storage.

    It performs the following actions:

    - Truncates the Bronze tables before loading data.
    - Uses BULK INSERT to load data from CSV files into Bronze tables.
    - Tracks the loading duration for each table.
    - Reports errors if the loading process fails.

Prerequisites:
    1. Bronze tables must already exist.
    2. Database-scoped credential must be configured.
    3. External data source 'MyAzureBlobStorage' must exist.
    4. CSV files must be uploaded to the Azure Blob Storage container.

CSV Files:
    cust_info.csv
    prd_info.csv
    sales_details.csv
    LOC_A101.csv
    CUST_AZ12.csv
    PX_CAT_G1V2.csv

Parameters:
    None.

Usage Example:
    EXEC bronze.load_bronze;

Platform: Azure SQL Database
================================================================================
*/


CREATE OR ALTER PROCEDURE bronze.load_bronze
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
        PRINT 'Loading Bronze Layer';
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

        PRINT '>> Truncating Table: bronze.crm_cust_info';
        TRUNCATE TABLE bronze.crm_cust_info;

        PRINT '>> Inserting Data Into: bronze.crm_cust_info';

        BULK INSERT bronze.crm_cust_info
        FROM 'cust_info.csv'
        WITH
        (
            DATA_SOURCE = 'MyAzureBlobStorage',
            FORMAT = 'CSV',
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a'
        );

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- CRM Product Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: bronze.crm_prd_info';
        TRUNCATE TABLE bronze.crm_prd_info;

        PRINT '>> Inserting Data Into: bronze.crm_prd_info';

        BULK INSERT bronze.crm_prd_info
        FROM 'prd_info.csv'
        WITH
        (
            DATA_SOURCE = 'MyAzureBlobStorage',
            FORMAT = 'CSV',
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a'
        );

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- CRM Sales Details
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: bronze.crm_sales_details';
        TRUNCATE TABLE bronze.crm_sales_details;

        PRINT '>> Inserting Data Into: bronze.crm_sales_details';

        BULK INSERT bronze.crm_sales_details
        FROM 'sales_details.csv'
        WITH
        (
            DATA_SOURCE = 'MyAzureBlobStorage',
            FORMAT = 'CSV',
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a'
        );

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

        PRINT '>> Truncating Table: bronze.erp_loc_a101';
        TRUNCATE TABLE bronze.erp_loc_a101;

        PRINT '>> Inserting Data Into: bronze.erp_loc_a101';

        BULK INSERT bronze.erp_loc_a101
        FROM 'LOC_A101.csv'
        WITH
        (
            DATA_SOURCE = 'MyAzureBlobStorage',
            FORMAT = 'CSV',
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a'
        );

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- ERP Customer Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: bronze.erp_cust_az12';
        TRUNCATE TABLE bronze.erp_cust_az12;

        PRINT '>> Inserting Data Into: bronze.erp_cust_az12';

        BULK INSERT bronze.erp_cust_az12
        FROM 'CUST_AZ12.csv'
        WITH
        (
            DATA_SOURCE = 'MyAzureBlobStorage',
            FORMAT = 'CSV',
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a'
        );

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        -- ERP Product Category Information
        SET @start_time = SYSDATETIME();

        PRINT '>> Truncating Table: bronze.erp_px_cat_g1v2';
        TRUNCATE TABLE bronze.erp_px_cat_g1v2;

        PRINT '>> Inserting Data Into: bronze.erp_px_cat_g1v2';

        BULK INSERT bronze.erp_px_cat_g1v2
        FROM 'PX_CAT_G1V2.csv'
        WITH
        (
            DATA_SOURCE = 'MyAzureBlobStorage',
            FORMAT = 'CSV',
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR = '0x0a'
        );

        SET @end_time = SYSDATETIME();

        PRINT '>> Load Duration: ' +
              CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR(20)) +
              ' seconds';

        PRINT '>> --------------------------------------------';


        /*
        =========================================================
        3. COMPLETE BRONZE LAYER LOAD
        =========================================================
        */

        COMMIT TRANSACTION;

        SET @batch_end_time = SYSDATETIME();

        PRINT '================================================';
        PRINT 'Loading Bronze Layer Completed Successfully';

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
        PRINT 'ERROR OCCURRED DURING BRONZE LAYER LOAD';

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

EXEC bronze.load_bronze;

================================================================================
*/
