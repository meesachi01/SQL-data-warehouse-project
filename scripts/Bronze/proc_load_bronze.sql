
/*
================================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
================================================================================

Script Purpose:
    This stored procedure loads data into the 'bronze' schema
    from external CSV files stored in Azure Blob Storage.

    It performs the following actions:

    - Truncates the Bronze tables before loading data.
    - Uses the BULK INSERT command to load data from CSV files
      into the Bronze tables.

Parameters:
    None.

    This stored procedure does not accept any parameters
    or return any values.

Usage Example:
    EXEC bronze.load_bronze;

================================================================================
*/


CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        PRINT '==========================================';
        PRINT 'Starting Bronze Layer Load';
        PRINT '==========================================';

        /*
        =========================================================
        1. TRUNCATE BRONZE TABLES
        =========================================================
        */

        TRUNCATE TABLE bronze.crm_cust_info;
        TRUNCATE TABLE bronze.crm_prd_info;
        TRUNCATE TABLE bronze.crm_sales_details;
        TRUNCATE TABLE bronze.erp_loc_a101;
        TRUNCATE TABLE bronze.erp_cust_az12;
        TRUNCATE TABLE bronze.erp_px_cat_g1v2;


        /*
        =========================================================
        2. LOAD CRM TABLES
        =========================================================
        */

        -- Load CRM Customer Information
        PRINT 'Loading CRM Customer Information';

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


        -- Load CRM Product Information
        PRINT 'Loading CRM Product Information';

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


        -- Load CRM Sales Details
        PRINT 'Loading CRM Sales Details';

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


        /*
        =========================================================
        3. LOAD ERP TABLES
        =========================================================
        */

        -- Load ERP Location Information
        PRINT 'Loading ERP Location Information';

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


        -- Load ERP Customer Information
        PRINT 'Loading ERP Customer Information';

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


        -- Load ERP Product Category Information
        PRINT 'Loading ERP Product Category Information';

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


        PRINT '==========================================';
        PRINT 'Bronze Layer Load Completed Successfully';
        PRINT '==========================================';

    END TRY

    BEGIN CATCH

        PRINT '==========================================';
        PRINT 'ERROR OCCURRED DURING BRONZE LAYER LOAD';
        PRINT ERROR_MESSAGE();
        PRINT '==========================================';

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
