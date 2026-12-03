/*
=========================================================
Project: Data Warehouse
Description: Initialising the Data Warehouse database
           and creating the Medallion Architecture schemas.
Database: DataWarehouse
Schemas: Bronze, Silver, Gold
=========================================================
*/

-- =====================================================
-- 1. Create Bronze Schema
-- Purpose: Store raw data from source systems (CSV files)
-- =====================================================

CREATE SCHEMA bronze;
GO


-- =====================================================
-- 2. Create Silver Schema
-- Purpose: Store cleaned and transformed data
-- =====================================================

CREATE SCHEMA silver;
GO


-- =====================================================
-- 3. Create Gold Schema
-- Purpose: Store business-ready data for reporting
-- =====================================================

CREATE SCHEMA gold;
GO


-- =====================================================
-- 4. Verify Schema Creation
-- =====================================================

SELECT
    name AS SchemaName
FROM sys.schemas
WHERE name IN ('bronze', 'silver', 'gold')
ORDER BY name;
GO
