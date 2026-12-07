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
        LOAD ERP TABLES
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

        COMMIT TRANSACTION;

        SET @batch_end_time = SYSDATETIME();

        PRINT '================================================';
        PRINT 'Loading Bronze Layer Completed Successfully';
        PRINT 'Total Load Duration: ' +
              CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR(20)) +
              ' seconds';
        PRINT '================================================';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        PRINT '================================================';
        PRINT 'ERROR OCCURRED DURING BRONZE LAYER LOAD';
        PRINT 'Error Number: ' + CAST(ERROR_NUMBER() AS NVARCHAR(20));
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error State: ' + CAST(ERROR_STATE() AS NVARCHAR(20));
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
