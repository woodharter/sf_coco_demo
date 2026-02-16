/*
=============================================================================
SNOWSKIS AND COMPANY - Analytics Data Model Setup
=============================================================================
Description: Creates the analytics data warehouse for Snowskis and Company,
             a ski and snowboard retailer.
             
Usage:       Run this script in Snowflake to create the database, schema,
             and all tables required for the analytics demo.

Author:      Generated with Cortex Code
Date:        February 16, 2026
=============================================================================
*/

-- ============================================================================
-- DATABASE AND SCHEMA SETUP
-- ============================================================================

CREATE DATABASE IF NOT EXISTS SNOWSKIS
    COMMENT = 'Snowskis and Company - Ski and Snowboard Retailer Analytics';

USE DATABASE SNOWSKIS;

CREATE SCHEMA IF NOT EXISTS ANALYTICS
    COMMENT = 'Analytics data warehouse with dimension and fact tables';

USE SCHEMA ANALYTICS;

-- ============================================================================
-- DIMENSION TABLES
-- ============================================================================

-- ----------------------------------------------------------------------------
-- DIM_DATE: Date dimension with ski-season specific attributes
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS DIM_DATE (
    DATE_KEY                INTEGER         NOT NULL PRIMARY KEY,
    FULL_DATE               DATE            NOT NULL,
    DAY_OF_WEEK             INTEGER         NOT NULL,
    DAY_NAME                VARCHAR(10)     NOT NULL,
    DAY_OF_MONTH            INTEGER         NOT NULL,
    DAY_OF_YEAR             INTEGER         NOT NULL,
    WEEK_OF_YEAR            INTEGER         NOT NULL,
    MONTH_NUMBER            INTEGER         NOT NULL,
    MONTH_NAME              VARCHAR(10)     NOT NULL,
    QUARTER                 INTEGER         NOT NULL,
    YEAR                    INTEGER         NOT NULL,
    FISCAL_YEAR             INTEGER         NOT NULL,
    FISCAL_QUARTER          INTEGER         NOT NULL,
    IS_WEEKEND              BOOLEAN         NOT NULL,
    IS_HOLIDAY              BOOLEAN         NOT NULL,
    HOLIDAY_NAME            VARCHAR(50),
    IS_PEAK_SKI_SEASON      BOOLEAN         NOT NULL    COMMENT 'Dec-Mar typically peak season',
    IS_PRESEASON            BOOLEAN         NOT NULL    COMMENT 'Sep-Nov for gear purchases',
    SEASON_NAME             VARCHAR(20)     NOT NULL    COMMENT 'Winter, Spring, Summer, Fall'
)
COMMENT = 'Date dimension with retail and ski-season specific attributes';

-- ----------------------------------------------------------------------------
-- DIM_CUSTOMER: Customer demographics and loyalty information
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS DIM_CUSTOMER (
    CUSTOMER_KEY            INTEGER         NOT NULL PRIMARY KEY,
    CUSTOMER_ID             VARCHAR(20)     NOT NULL,
    FIRST_NAME              VARCHAR(50)     NOT NULL,
    LAST_NAME               VARCHAR(50)     NOT NULL,
    EMAIL                   VARCHAR(100),
    PHONE                   VARCHAR(20),
    ADDRESS_LINE1           VARCHAR(100),
    ADDRESS_LINE2           VARCHAR(100),
    CITY                    VARCHAR(50),
    STATE                   VARCHAR(50),
    POSTAL_CODE             VARCHAR(20),
    COUNTRY                 VARCHAR(50)     DEFAULT 'USA',
    DATE_OF_BIRTH           DATE,
    GENDER                  VARCHAR(20),
    LOYALTY_TIER            VARCHAR(20)     COMMENT 'Bronze, Silver, Gold, Platinum',
    LOYALTY_POINTS          INTEGER         DEFAULT 0,
    ACQUISITION_CHANNEL     VARCHAR(50)     COMMENT 'Online, In-Store, Referral, Social Media',
    ACQUISITION_DATE        DATE,
    PREFERRED_SPORT         VARCHAR(20)     COMMENT 'Skiing, Snowboarding, Both',
    SKILL_LEVEL             VARCHAR(20)     COMMENT 'Beginner, Intermediate, Advanced, Expert',
    IS_ACTIVE               BOOLEAN         DEFAULT TRUE,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Customer dimension with demographics, loyalty, and skiing preferences';

-- ----------------------------------------------------------------------------
-- DIM_PRODUCT: Product catalog for skis, snowboards, and gear
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS DIM_PRODUCT (
    PRODUCT_KEY             INTEGER         NOT NULL PRIMARY KEY,
    PRODUCT_ID              VARCHAR(20)     NOT NULL,
    PRODUCT_NAME            VARCHAR(100)    NOT NULL,
    PRODUCT_DESCRIPTION     VARCHAR(500),
    CATEGORY                VARCHAR(50)     NOT NULL    COMMENT 'Skis, Snowboards, Boots, Bindings, Apparel, Accessories',
    SUBCATEGORY             VARCHAR(50)     COMMENT 'e.g., All-Mountain, Powder, Park, Racing',
    BRAND                   VARCHAR(50)     NOT NULL,
    SUPPLIER_KEY            INTEGER,
    MODEL_YEAR              INTEGER,
    SIZE                    VARCHAR(20),
    COLOR                   VARCHAR(30),
    GENDER_TARGET           VARCHAR(20)     COMMENT 'Mens, Womens, Unisex, Kids',
    SKILL_LEVEL_TARGET      VARCHAR(20)     COMMENT 'Beginner, Intermediate, Advanced, Expert',
    UNIT_COST               DECIMAL(10,2)   NOT NULL,
    UNIT_PRICE              DECIMAL(10,2)   NOT NULL,
    MSRP                    DECIMAL(10,2),
    WEIGHT_KG               DECIMAL(5,2),
    IS_RENTAL_ELIGIBLE      BOOLEAN         DEFAULT FALSE,
    IS_ACTIVE               BOOLEAN         DEFAULT TRUE,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Product dimension for ski and snowboard equipment, apparel, and accessories';

-- ----------------------------------------------------------------------------
-- DIM_STORE: Retail store locations
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS DIM_STORE (
    STORE_KEY               INTEGER         NOT NULL PRIMARY KEY,
    STORE_ID                VARCHAR(20)     NOT NULL,
    STORE_NAME              VARCHAR(100)    NOT NULL,
    STORE_TYPE              VARCHAR(30)     NOT NULL    COMMENT 'Flagship, Standard, Outlet, Resort',
    ADDRESS_LINE1           VARCHAR(100),
    ADDRESS_LINE2           VARCHAR(100),
    CITY                    VARCHAR(50)     NOT NULL,
    STATE                   VARCHAR(50)     NOT NULL,
    POSTAL_CODE             VARCHAR(20),
    COUNTRY                 VARCHAR(50)     DEFAULT 'USA',
    REGION                  VARCHAR(50)     COMMENT 'West, Mountain, Northeast, etc.',
    LATITUDE                DECIMAL(9,6),
    LONGITUDE               DECIMAL(9,6),
    NEAREST_RESORT          VARCHAR(100)    COMMENT 'Closest ski resort name',
    DISTANCE_TO_RESORT_MI   DECIMAL(6,2)    COMMENT 'Miles to nearest resort',
    SQUARE_FOOTAGE          INTEGER,
    OPENING_DATE            DATE,
    MANAGER_NAME            VARCHAR(100),
    PHONE                   VARCHAR(20),
    HAS_RENTAL_SHOP         BOOLEAN         DEFAULT FALSE,
    HAS_REPAIR_SHOP         BOOLEAN         DEFAULT FALSE,
    IS_ACTIVE               BOOLEAN         DEFAULT TRUE,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Store dimension with location details and resort proximity';

-- ----------------------------------------------------------------------------
-- DIM_EMPLOYEE: Sales staff and store employees
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS DIM_EMPLOYEE (
    EMPLOYEE_KEY            INTEGER         NOT NULL PRIMARY KEY,
    EMPLOYEE_ID             VARCHAR(20)     NOT NULL,
    FIRST_NAME              VARCHAR(50)     NOT NULL,
    LAST_NAME               VARCHAR(50)     NOT NULL,
    EMAIL                   VARCHAR(100),
    PHONE                   VARCHAR(20),
    HIRE_DATE               DATE            NOT NULL,
    TERMINATION_DATE        DATE,
    JOB_TITLE               VARCHAR(50)     NOT NULL,
    DEPARTMENT              VARCHAR(50),
    STORE_KEY               INTEGER         COMMENT 'Primary store assignment',
    MANAGER_EMPLOYEE_KEY    INTEGER         COMMENT 'Self-referencing for hierarchy',
    HOURLY_RATE             DECIMAL(8,2),
    COMMISSION_RATE         DECIMAL(5,4)    COMMENT 'Commission percentage on sales',
    IS_CERTIFIED_TECH       BOOLEAN         DEFAULT FALSE   COMMENT 'Certified for equipment tuning',
    CERTIFICATIONS          VARCHAR(200)    COMMENT 'e.g., Boot Fitting, Binding Mount',
    IS_ACTIVE               BOOLEAN         DEFAULT TRUE,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Employee dimension for sales staff and performance tracking';

-- ----------------------------------------------------------------------------
-- DIM_PROMOTION: Marketing campaigns and discount programs
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS DIM_PROMOTION (
    PROMOTION_KEY           INTEGER         NOT NULL PRIMARY KEY,
    PROMOTION_ID            VARCHAR(20)     NOT NULL,
    PROMOTION_NAME          VARCHAR(100)    NOT NULL,
    PROMOTION_DESCRIPTION   VARCHAR(500),
    PROMOTION_TYPE          VARCHAR(50)     NOT NULL    COMMENT 'Seasonal Sale, Clearance, Holiday, Loyalty, Bundle',
    DISCOUNT_TYPE           VARCHAR(30)     NOT NULL    COMMENT 'Percentage, Fixed Amount, BOGO, Bundle',
    DISCOUNT_VALUE          DECIMAL(10,2)   COMMENT 'Percentage or dollar amount',
    MINIMUM_PURCHASE        DECIMAL(10,2)   COMMENT 'Minimum spend to qualify',
    START_DATE              DATE            NOT NULL,
    END_DATE                DATE            NOT NULL,
    TARGET_CATEGORY         VARCHAR(50)     COMMENT 'Specific product category or ALL',
    TARGET_LOYALTY_TIER     VARCHAR(20)     COMMENT 'Specific tier or ALL',
    MARKETING_CHANNEL       VARCHAR(50)     COMMENT 'Email, Social, In-Store, Web',
    BUDGET_AMOUNT           DECIMAL(12,2),
    IS_ACTIVE               BOOLEAN         DEFAULT TRUE,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Promotion dimension for marketing campaigns and discount tracking';

-- ----------------------------------------------------------------------------
-- DIM_SUPPLIER: Brands and equipment suppliers
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS DIM_SUPPLIER (
    SUPPLIER_KEY            INTEGER         NOT NULL PRIMARY KEY,
    SUPPLIER_ID             VARCHAR(20)     NOT NULL,
    SUPPLIER_NAME           VARCHAR(100)    NOT NULL,
    BRAND_NAME              VARCHAR(50)     NOT NULL    COMMENT 'Brand sold under',
    CONTACT_NAME            VARCHAR(100),
    CONTACT_EMAIL           VARCHAR(100),
    CONTACT_PHONE           VARCHAR(20),
    ADDRESS_LINE1           VARCHAR(100),
    ADDRESS_LINE2           VARCHAR(100),
    CITY                    VARCHAR(50),
    STATE                   VARCHAR(50),
    POSTAL_CODE             VARCHAR(20),
    COUNTRY                 VARCHAR(50),
    PRODUCT_CATEGORIES      VARCHAR(200)    COMMENT 'Categories supplied: Skis, Boards, etc.',
    LEAD_TIME_DAYS          INTEGER         COMMENT 'Average order lead time',
    PAYMENT_TERMS           VARCHAR(50)     COMMENT 'Net 30, Net 60, etc.',
    IS_PREFERRED            BOOLEAN         DEFAULT FALSE,
    CONTRACT_START_DATE     DATE,
    CONTRACT_END_DATE       DATE,
    IS_ACTIVE               BOOLEAN         DEFAULT TRUE,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Supplier dimension for brands and equipment manufacturers';


-- ============================================================================
-- FACT TABLES
-- ============================================================================

-- ----------------------------------------------------------------------------
-- FACT_SALES: Sales transactions at line-item grain
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS FACT_SALES (
    SALES_KEY               INTEGER         NOT NULL PRIMARY KEY,
    TRANSACTION_ID          VARCHAR(30)     NOT NULL,
    TRANSACTION_LINE        INTEGER         NOT NULL,
    DATE_KEY                INTEGER         NOT NULL,
    CUSTOMER_KEY            INTEGER,
    PRODUCT_KEY             INTEGER         NOT NULL,
    STORE_KEY               INTEGER         NOT NULL,
    EMPLOYEE_KEY            INTEGER,
    PROMOTION_KEY           INTEGER,
    
    -- Measures
    QUANTITY                INTEGER         NOT NULL,
    UNIT_PRICE              DECIMAL(10,2)   NOT NULL,
    UNIT_COST               DECIMAL(10,2)   NOT NULL,
    DISCOUNT_AMOUNT         DECIMAL(10,2)   DEFAULT 0,
    TAX_AMOUNT              DECIMAL(10,2)   DEFAULT 0,
    GROSS_AMOUNT            DECIMAL(12,2)   NOT NULL    COMMENT 'Quantity * Unit Price',
    NET_AMOUNT              DECIMAL(12,2)   NOT NULL    COMMENT 'Gross - Discount + Tax',
    PROFIT_AMOUNT           DECIMAL(12,2)   NOT NULL    COMMENT 'Net - (Quantity * Unit Cost)',
    
    -- Transaction attributes
    PAYMENT_METHOD          VARCHAR(30)     COMMENT 'Credit, Debit, Cash, Gift Card',
    IS_ONLINE_ORDER         BOOLEAN         DEFAULT FALSE,
    ORDER_CHANNEL           VARCHAR(30)     COMMENT 'In-Store, Web, Mobile App, Phone',
    
    -- Timestamps
    TRANSACTION_TIMESTAMP   TIMESTAMP_NTZ   NOT NULL,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Sales fact table at transaction line-item grain';

-- ----------------------------------------------------------------------------
-- FACT_INVENTORY: Inventory snapshots by product and store
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS FACT_INVENTORY (
    INVENTORY_KEY           INTEGER         NOT NULL PRIMARY KEY,
    DATE_KEY                INTEGER         NOT NULL,
    PRODUCT_KEY             INTEGER         NOT NULL,
    STORE_KEY               INTEGER         NOT NULL,
    
    -- Measures
    QUANTITY_ON_HAND        INTEGER         NOT NULL,
    QUANTITY_ON_ORDER       INTEGER         DEFAULT 0,
    QUANTITY_RESERVED       INTEGER         DEFAULT 0   COMMENT 'Reserved for pending orders',
    QUANTITY_AVAILABLE      INTEGER         NOT NULL    COMMENT 'On Hand - Reserved',
    REORDER_POINT           INTEGER         COMMENT 'Minimum before reorder triggered',
    REORDER_QUANTITY        INTEGER         COMMENT 'Standard reorder amount',
    DAYS_OF_SUPPLY          DECIMAL(6,2)    COMMENT 'Estimated days until stockout',
    INVENTORY_VALUE         DECIMAL(12,2)   NOT NULL    COMMENT 'Quantity * Unit Cost',
    
    -- Snapshot timestamp
    SNAPSHOT_TIMESTAMP      TIMESTAMP_NTZ   NOT NULL,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Inventory snapshot fact table for stock level tracking';

-- ----------------------------------------------------------------------------
-- FACT_RETURNS: Product returns and exchanges
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS FACT_RETURNS (
    RETURN_KEY              INTEGER         NOT NULL PRIMARY KEY,
    RETURN_ID               VARCHAR(30)     NOT NULL,
    RETURN_LINE             INTEGER         NOT NULL,
    ORIGINAL_SALES_KEY      INTEGER         COMMENT 'Reference to original FACT_SALES record',
    DATE_KEY                INTEGER         NOT NULL    COMMENT 'Return date',
    ORIGINAL_SALE_DATE_KEY  INTEGER         COMMENT 'Original purchase date',
    CUSTOMER_KEY            INTEGER,
    PRODUCT_KEY             INTEGER         NOT NULL,
    STORE_KEY               INTEGER         NOT NULL    COMMENT 'Store where return processed',
    EMPLOYEE_KEY            INTEGER,
    
    -- Measures
    QUANTITY                INTEGER         NOT NULL,
    REFUND_AMOUNT           DECIMAL(10,2)   NOT NULL,
    RESTOCKING_FEE          DECIMAL(10,2)   DEFAULT 0,
    NET_REFUND_AMOUNT       DECIMAL(10,2)   NOT NULL    COMMENT 'Refund - Restocking Fee',
    
    -- Return attributes
    RETURN_REASON           VARCHAR(100)    NOT NULL    COMMENT 'Defective, Wrong Size, Changed Mind, etc.',
    RETURN_CONDITION        VARCHAR(50)     COMMENT 'New, Like New, Used, Damaged',
    RETURN_TYPE             VARCHAR(30)     NOT NULL    COMMENT 'Refund, Exchange, Store Credit',
    DAYS_SINCE_PURCHASE     INTEGER         COMMENT 'Days between purchase and return',
    
    -- Timestamps
    RETURN_TIMESTAMP        TIMESTAMP_NTZ   NOT NULL,
    CREATED_AT              TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Returns fact table for tracking product returns and exchanges';


-- ============================================================================
-- OPTIONAL: Create views for common analytics queries
-- ============================================================================

-- View: Daily Sales Summary
CREATE OR REPLACE VIEW V_DAILY_SALES_SUMMARY AS
SELECT 
    d.FULL_DATE,
    d.DAY_NAME,
    d.MONTH_NAME,
    d.YEAR,
    d.IS_PEAK_SKI_SEASON,
    s.STORE_NAME,
    s.REGION,
    COUNT(DISTINCT f.TRANSACTION_ID) AS TRANSACTION_COUNT,
    SUM(f.QUANTITY) AS UNITS_SOLD,
    SUM(f.GROSS_AMOUNT) AS GROSS_SALES,
    SUM(f.NET_AMOUNT) AS NET_SALES,
    SUM(f.PROFIT_AMOUNT) AS PROFIT
FROM FACT_SALES f
JOIN DIM_DATE d ON f.DATE_KEY = d.DATE_KEY
JOIN DIM_STORE s ON f.STORE_KEY = s.STORE_KEY
GROUP BY 
    d.FULL_DATE, d.DAY_NAME, d.MONTH_NAME, d.YEAR, 
    d.IS_PEAK_SKI_SEASON, s.STORE_NAME, s.REGION;

-- View: Product Performance Summary
CREATE OR REPLACE VIEW V_PRODUCT_PERFORMANCE AS
SELECT 
    p.CATEGORY,
    p.SUBCATEGORY,
    p.BRAND,
    p.PRODUCT_NAME,
    p.SKILL_LEVEL_TARGET,
    SUM(f.QUANTITY) AS UNITS_SOLD,
    SUM(f.NET_AMOUNT) AS TOTAL_REVENUE,
    SUM(f.PROFIT_AMOUNT) AS TOTAL_PROFIT,
    AVG(f.DISCOUNT_AMOUNT) AS AVG_DISCOUNT,
    COUNT(DISTINCT f.CUSTOMER_KEY) AS UNIQUE_CUSTOMERS
FROM FACT_SALES f
JOIN DIM_PRODUCT p ON f.PRODUCT_KEY = p.PRODUCT_KEY
GROUP BY 
    p.CATEGORY, p.SUBCATEGORY, p.BRAND, 
    p.PRODUCT_NAME, p.SKILL_LEVEL_TARGET;

-- View: Customer Lifetime Value
CREATE OR REPLACE VIEW V_CUSTOMER_LIFETIME_VALUE AS
SELECT 
    c.CUSTOMER_KEY,
    c.CUSTOMER_ID,
    c.FIRST_NAME,
    c.LAST_NAME,
    c.LOYALTY_TIER,
    c.PREFERRED_SPORT,
    c.SKILL_LEVEL,
    c.ACQUISITION_CHANNEL,
    MIN(d.FULL_DATE) AS FIRST_PURCHASE_DATE,
    MAX(d.FULL_DATE) AS LAST_PURCHASE_DATE,
    COUNT(DISTINCT f.TRANSACTION_ID) AS TOTAL_TRANSACTIONS,
    SUM(f.QUANTITY) AS TOTAL_UNITS_PURCHASED,
    SUM(f.NET_AMOUNT) AS LIFETIME_VALUE,
    AVG(f.NET_AMOUNT) AS AVG_TRANSACTION_VALUE
FROM FACT_SALES f
JOIN DIM_CUSTOMER c ON f.CUSTOMER_KEY = c.CUSTOMER_KEY
JOIN DIM_DATE d ON f.DATE_KEY = d.DATE_KEY
GROUP BY 
    c.CUSTOMER_KEY, c.CUSTOMER_ID, c.FIRST_NAME, c.LAST_NAME,
    c.LOYALTY_TIER, c.PREFERRED_SPORT, c.SKILL_LEVEL, c.ACQUISITION_CHANNEL;


-- ============================================================================
-- GRANT STATEMENTS (Optional - uncomment and modify as needed)
-- ============================================================================
/*
-- Create a role for demo users
CREATE ROLE IF NOT EXISTS SNOWSKIS_ANALYST;

-- Grant usage on database and schema
GRANT USAGE ON DATABASE SNOWSKIS TO ROLE SNOWSKIS_ANALYST;
GRANT USAGE ON SCHEMA SNOWSKIS.ANALYTICS TO ROLE SNOWSKIS_ANALYST;

-- Grant SELECT on all tables and views
GRANT SELECT ON ALL TABLES IN SCHEMA SNOWSKIS.ANALYTICS TO ROLE SNOWSKIS_ANALYST;
GRANT SELECT ON ALL VIEWS IN SCHEMA SNOWSKIS.ANALYTICS TO ROLE SNOWSKIS_ANALYST;

-- Grant future privileges
GRANT SELECT ON FUTURE TABLES IN SCHEMA SNOWSKIS.ANALYTICS TO ROLE SNOWSKIS_ANALYST;
GRANT SELECT ON FUTURE VIEWS IN SCHEMA SNOWSKIS.ANALYTICS TO ROLE SNOWSKIS_ANALYST;
*/


-- ============================================================================
-- SETUP COMPLETE
-- ============================================================================
-- Next steps:
-- 1. Populate dimension tables with reference data
-- 2. Load fact tables with transaction data
-- 3. Run sample queries to validate the model
-- ============================================================================
