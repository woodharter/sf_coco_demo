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

CREATE SCHEMA IF NOT EXISTS SNOWSKIS.ANALYTICS
    COMMENT = 'Analytics data warehouse with dimension and fact tables';

-- ============================================================================
-- DIMENSION TABLES
-- ============================================================================

-- ----------------------------------------------------------------------------
-- DIM_DATE: Date dimension with ski-season specific attributes
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.DIM_DATE (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.DIM_CUSTOMER (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.DIM_PRODUCT (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.DIM_STORE (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.DIM_EMPLOYEE (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.DIM_PROMOTION (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.DIM_SUPPLIER (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.FACT_SALES (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.FACT_INVENTORY (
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
CREATE TABLE IF NOT EXISTS SNOWSKIS.ANALYTICS.FACT_RETURNS (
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
CREATE OR REPLACE VIEW SNOWSKIS.ANALYTICS.V_DAILY_SALES_SUMMARY AS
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
FROM SNOWSKIS.ANALYTICS.FACT_SALES f
JOIN SNOWSKIS.ANALYTICS.DIM_DATE d ON f.DATE_KEY = d.DATE_KEY
JOIN SNOWSKIS.ANALYTICS.DIM_STORE s ON f.STORE_KEY = s.STORE_KEY
GROUP BY 
    d.FULL_DATE, d.DAY_NAME, d.MONTH_NAME, d.YEAR, 
    d.IS_PEAK_SKI_SEASON, s.STORE_NAME, s.REGION;

-- View: Product Performance Summary
CREATE OR REPLACE VIEW SNOWSKIS.ANALYTICS.V_PRODUCT_PERFORMANCE AS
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
FROM SNOWSKIS.ANALYTICS.FACT_SALES f
JOIN SNOWSKIS.ANALYTICS.DIM_PRODUCT p ON f.PRODUCT_KEY = p.PRODUCT_KEY
GROUP BY 
    p.CATEGORY, p.SUBCATEGORY, p.BRAND, 
    p.PRODUCT_NAME, p.SKILL_LEVEL_TARGET;

-- View: Customer Lifetime Value
CREATE OR REPLACE VIEW SNOWSKIS.ANALYTICS.V_CUSTOMER_LIFETIME_VALUE AS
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
FROM SNOWSKIS.ANALYTICS.FACT_SALES f
JOIN SNOWSKIS.ANALYTICS.DIM_CUSTOMER c ON f.CUSTOMER_KEY = c.CUSTOMER_KEY
JOIN SNOWSKIS.ANALYTICS.DIM_DATE d ON f.DATE_KEY = d.DATE_KEY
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
-- DATA GENERATION
-- ============================================================================
-- Generates 6 months historical (Aug 2025 - Jan 2026) and 3 months future 
-- (Feb - Apr 2026) data with seasonal patterns and anomalies
-- ============================================================================

-- ----------------------------------------------------------------------------
-- POPULATE DIM_DATE (Aug 1, 2025 through May 31, 2026)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.DIM_DATE
WITH date_spine AS (
    SELECT DATEADD(day, SEQ4(), '2025-08-01'::DATE) AS dt
    FROM TABLE(GENERATOR(ROWCOUNT => 304))  -- Aug 1, 2025 to May 31, 2026
)
SELECT 
    TO_NUMBER(TO_CHAR(dt, 'YYYYMMDD')) AS DATE_KEY,
    dt AS FULL_DATE,
    DAYOFWEEK(dt) AS DAY_OF_WEEK,
    DAYNAME(dt) AS DAY_NAME,
    DAY(dt) AS DAY_OF_MONTH,
    DAYOFYEAR(dt) AS DAY_OF_YEAR,
    WEEKOFYEAR(dt) AS WEEK_OF_YEAR,
    MONTH(dt) AS MONTH_NUMBER,
    MONTHNAME(dt) AS MONTH_NAME,
    QUARTER(dt) AS QUARTER,
    YEAR(dt) AS YEAR,
    CASE WHEN MONTH(dt) >= 7 THEN YEAR(dt) + 1 ELSE YEAR(dt) END AS FISCAL_YEAR,
    CASE 
        WHEN MONTH(dt) IN (7,8,9) THEN 1
        WHEN MONTH(dt) IN (10,11,12) THEN 2
        WHEN MONTH(dt) IN (1,2,3) THEN 3
        ELSE 4 
    END AS FISCAL_QUARTER,
    DAYOFWEEK(dt) IN (0, 6) AS IS_WEEKEND,
    CASE 
        WHEN dt = '2025-09-01' THEN TRUE  -- Labor Day
        WHEN dt = '2025-11-27' THEN TRUE  -- Thanksgiving
        WHEN dt = '2025-11-28' THEN TRUE  -- Black Friday
        WHEN dt = '2025-12-24' THEN TRUE  -- Christmas Eve
        WHEN dt = '2025-12-25' THEN TRUE  -- Christmas
        WHEN dt = '2025-12-31' THEN TRUE  -- New Year's Eve
        WHEN dt = '2026-01-01' THEN TRUE  -- New Year's Day
        WHEN dt = '2026-01-19' THEN TRUE  -- MLK Day
        WHEN dt = '2026-02-16' THEN TRUE  -- Presidents Day
        ELSE FALSE 
    END AS IS_HOLIDAY,
    CASE 
        WHEN dt = '2025-09-01' THEN 'Labor Day'
        WHEN dt = '2025-11-27' THEN 'Thanksgiving'
        WHEN dt = '2025-11-28' THEN 'Black Friday'
        WHEN dt = '2025-12-24' THEN 'Christmas Eve'
        WHEN dt = '2025-12-25' THEN 'Christmas'
        WHEN dt = '2025-12-31' THEN 'New Years Eve'
        WHEN dt = '2026-01-01' THEN 'New Years Day'
        WHEN dt = '2026-01-19' THEN 'MLK Day'
        WHEN dt = '2026-02-16' THEN 'Presidents Day'
        ELSE NULL 
    END AS HOLIDAY_NAME,
    MONTH(dt) IN (12, 1, 2, 3) AS IS_PEAK_SKI_SEASON,
    MONTH(dt) IN (9, 10, 11) AS IS_PRESEASON,
    CASE 
        WHEN MONTH(dt) IN (12, 1, 2) THEN 'Winter'
        WHEN MONTH(dt) IN (3, 4, 5) THEN 'Spring'
        WHEN MONTH(dt) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END AS SEASON_NAME
FROM date_spine;

-- ----------------------------------------------------------------------------
-- POPULATE DIM_SUPPLIER (Equipment and apparel brands)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.DIM_SUPPLIER VALUES
(1, 'SUP001', 'Rossignol Group', 'Rossignol', 'Pierre Dupont', 'pierre@rossignol.com', '+33-4-5678-9012', '98 Rue des Berges', NULL, 'Saint-Jean-de-Moirans', NULL, '38430', 'France', 'Skis, Boots, Bindings', 45, 'Net 60', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(2, 'SUP002', 'Amer Sports', 'Salomon', 'Marie Laurent', 'marie@salomon.com', '+33-4-5012-3456', 'Annecy Design Center', NULL, 'Annecy', NULL, '74000', 'France', 'Skis, Snowboards, Boots, Bindings', 30, 'Net 45', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(3, 'SUP003', 'Burton Snowboards', 'Burton', 'Jake Carpenter', 'jake@burton.com', '+1-802-862-4500', '80 Industrial Parkway', NULL, 'Burlington', 'Vermont', '05401', 'USA', 'Snowboards, Boots, Bindings, Apparel', 21, 'Net 30', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(4, 'SUP004', 'Atomic Austria GmbH', 'Atomic', 'Hans Mueller', 'hans@atomic.com', '+43-5356-6001', 'Atomic Strasse 1', NULL, 'Altenmarkt', NULL, '5541', 'Austria', 'Skis, Boots, Bindings', 60, 'Net 60', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(5, 'SUP005', 'K2 Sports', 'K2', 'Sarah Johnson', 'sarah@k2sports.com', '+1-206-555-0100', '4201 6th Ave S', NULL, 'Seattle', 'Washington', '98108', 'USA', 'Skis, Snowboards, Boots', 28, 'Net 30', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(6, 'SUP006', 'Tecnica Group', 'Nordica', 'Marco Bianchi', 'marco@tecnicagroup.com', '+39-0423-7631', 'Via Fante d Itallia', NULL, 'Giavera del Montello', NULL, '31040', 'Italy', 'Skis, Boots', 50, 'Net 45', FALSE, '2024-06-01', '2026-05-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(7, 'SUP007', 'The North Face Inc', 'The North Face', 'Emily Chen', 'emily@thenorthface.com', '+1-510-555-0200', '3411 Alameda Ave', NULL, 'Alameda', 'California', '94501', 'USA', 'Apparel, Accessories', 14, 'Net 30', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(8, 'SUP008', 'Patagonia Inc', 'Patagonia', 'Ryan Walsh', 'ryan@patagonia.com', '+1-805-555-0300', '259 W Santa Clara St', NULL, 'Ventura', 'California', '93001', 'USA', 'Apparel, Accessories', 21, 'Net 30', FALSE, '2024-03-01', '2026-02-28', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(9, 'SUP009', 'Oakley Inc', 'Oakley', 'Tom Richards', 'tom@oakley.com', '+1-949-555-0400', '1 Icon', NULL, 'Foothill Ranch', 'California', '92610', 'USA', 'Accessories', 14, 'Net 30', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(10, 'SUP010', 'Smith Optics', 'Smith', 'Lisa Park', 'lisa@smithoptics.com', '+1-208-555-0500', '280 Northwood Way', NULL, 'Ketchum', 'Idaho', '83340', 'USA', 'Accessories', 14, 'Net 30', TRUE, '2024-01-01', '2026-12-31', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP());

-- ----------------------------------------------------------------------------
-- POPULATE DIM_STORE (Resort and urban locations)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.DIM_STORE VALUES
(1, 'STR001', 'SnowSkis Vail Village', 'Resort', '141 E Meadow Dr', 'Suite 100', 'Vail', 'Colorado', '81657', 'USA', 'Mountain', 39.6403, -106.3742, 'Vail Mountain', 0.5, 4500, '2018-11-01', 'Marcus Thompson', '+1-970-555-0101', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(2, 'STR002', 'SnowSkis Park City Main', 'Flagship', '333 Main Street', NULL, 'Park City', 'Utah', '84060', 'USA', 'Mountain', 40.6461, -111.4980, 'Park City Mountain', 1.2, 6200, '2015-09-15', 'Jennifer Walsh', '+1-435-555-0102', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(3, 'STR003', 'SnowSkis Aspen Base', 'Resort', '520 E Durant Ave', NULL, 'Aspen', 'Colorado', '81611', 'USA', 'Mountain', 39.1911, -106.8175, 'Aspen Mountain', 0.3, 3800, '2019-12-01', 'David Kim', '+1-970-555-0103', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(4, 'STR004', 'SnowSkis Denver Flagship', 'Flagship', '1601 Blake Street', 'Suite 150', 'Denver', 'Colorado', '80202', 'USA', 'Mountain', 39.7508, -104.9966, 'Multiple', 65.0, 8500, '2012-06-01', 'Amanda Rodriguez', '+1-303-555-0104', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(5, 'STR005', 'SnowSkis Salt Lake City', 'Standard', '15 W South Temple', NULL, 'Salt Lake City', 'Utah', '84101', 'USA', 'Mountain', 40.7608, -111.8910, 'Multiple', 28.0, 5200, '2016-08-01', 'Brian Foster', '+1-801-555-0105', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(6, 'STR006', 'SnowSkis Lake Tahoe', 'Resort', '4000 Lake Tahoe Blvd', 'Unit 12', 'South Lake Tahoe', 'California', '96150', 'USA', 'West', 38.9399, -119.9772, 'Heavenly', 2.1, 4100, '2017-10-15', 'Nicole Chen', '+1-530-555-0106', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(7, 'STR007', 'SnowSkis Seattle', 'Standard', '1420 5th Avenue', 'Suite 200', 'Seattle', 'Washington', '98101', 'USA', 'West', 47.6101, -122.3344, 'Crystal Mountain', 76.0, 4800, '2014-07-01', 'Kevin OBrien', '+1-206-555-0107', FALSE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(8, 'STR008', 'SnowSkis Jackson Hole', 'Resort', '45 W Broadway', NULL, 'Jackson', 'Wyoming', '83001', 'USA', 'Mountain', 43.4799, -110.7624, 'Jackson Hole', 12.0, 3200, '2020-11-15', 'Sarah Mitchell', '+1-307-555-0108', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(9, 'STR009', 'SnowSkis Burlington', 'Standard', '100 Church Street', NULL, 'Burlington', 'Vermont', '05401', 'USA', 'Northeast', 44.4759, -73.2121, 'Stowe', 35.0, 3900, '2013-09-01', 'Michael Brown', '+1-802-555-0109', TRUE, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(10, 'STR010', 'SnowSkis Online Warehouse', 'Outlet', '8500 Distribution Way', NULL, 'Reno', 'Nevada', '89506', 'USA', 'West', 39.5497, -119.8483, 'Multiple', 45.0, 25000, '2010-01-01', 'Operations Team', '+1-775-555-0110', FALSE, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP());

-- ----------------------------------------------------------------------------
-- POPULATE DIM_EMPLOYEE (Sales staff across stores)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.DIM_EMPLOYEE VALUES
(1, 'EMP001', 'Marcus', 'Thompson', 'marcus.t@snowskis.com', '+1-970-555-1001', '2018-11-01', NULL, 'Store Manager', 'Retail', 1, NULL, 35.00, 0.02, TRUE, 'Boot Fitting, Binding Mount', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(2, 'EMP002', 'Ashley', 'Rivera', 'ashley.r@snowskis.com', '+1-970-555-1002', '2019-10-15', NULL, 'Senior Sales Associate', 'Retail', 1, 1, 22.00, 0.04, TRUE, 'Boot Fitting', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(3, 'EMP003', 'Tyler', 'Johnson', 'tyler.j@snowskis.com', '+1-970-555-1003', '2021-11-01', NULL, 'Sales Associate', 'Retail', 1, 1, 18.00, 0.03, FALSE, NULL, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(4, 'EMP004', 'Jennifer', 'Walsh', 'jennifer.w@snowskis.com', '+1-435-555-1004', '2015-09-15', NULL, 'Store Manager', 'Retail', 2, NULL, 38.00, 0.025, TRUE, 'Boot Fitting, Binding Mount, Ski Tuning', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(5, 'EMP005', 'Brandon', 'Lee', 'brandon.l@snowskis.com', '+1-435-555-1005', '2017-08-01', NULL, 'Senior Sales Associate', 'Retail', 2, 4, 24.00, 0.04, TRUE, 'Boot Fitting, Binding Mount', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(6, 'EMP006', 'Megan', 'Foster', 'megan.f@snowskis.com', '+1-435-555-1006', '2020-09-15', NULL, 'Sales Associate', 'Retail', 2, 4, 19.00, 0.03, TRUE, 'Boot Fitting', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(7, 'EMP007', 'Chris', 'Martinez', 'chris.m@snowskis.com', '+1-435-555-1007', '2022-10-01', NULL, 'Sales Associate', 'Retail', 2, 4, 17.50, 0.03, FALSE, NULL, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(8, 'EMP008', 'David', 'Kim', 'david.k@snowskis.com', '+1-970-555-1008', '2019-12-01', NULL, 'Store Manager', 'Retail', 3, NULL, 36.00, 0.02, TRUE, 'Boot Fitting, Ski Tuning', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(9, 'EMP009', 'Rachel', 'Green', 'rachel.g@snowskis.com', '+1-970-555-1009', '2020-11-15', NULL, 'Senior Sales Associate', 'Retail', 3, 8, 23.00, 0.04, TRUE, 'Boot Fitting', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(10, 'EMP010', 'Amanda', 'Rodriguez', 'amanda.r@snowskis.com', '+1-303-555-1010', '2012-06-01', NULL, 'Store Manager', 'Retail', 4, NULL, 42.00, 0.02, TRUE, 'Boot Fitting, Binding Mount, Ski Tuning', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(11, 'EMP011', 'James', 'Wilson', 'james.w@snowskis.com', '+1-303-555-1011', '2014-03-01', NULL, 'Assistant Manager', 'Retail', 4, 10, 32.00, 0.03, TRUE, 'Boot Fitting, Binding Mount', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(12, 'EMP012', 'Emily', 'Clark', 'emily.c@snowskis.com', '+1-303-555-1012', '2018-07-15', NULL, 'Senior Sales Associate', 'Retail', 4, 10, 25.00, 0.04, TRUE, 'Boot Fitting', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(13, 'EMP013', 'Daniel', 'Wright', 'daniel.w@snowskis.com', '+1-303-555-1013', '2020-01-10', NULL, 'Sales Associate', 'Retail', 4, 10, 19.50, 0.03, FALSE, NULL, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(14, 'EMP014', 'Sophia', 'Anderson', 'sophia.a@snowskis.com', '+1-303-555-1014', '2021-09-01', NULL, 'Sales Associate', 'Retail', 4, 10, 18.00, 0.03, FALSE, NULL, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(15, 'EMP015', 'Brian', 'Foster', 'brian.f@snowskis.com', '+1-801-555-1015', '2016-08-01', NULL, 'Store Manager', 'Retail', 5, NULL, 34.00, 0.02, TRUE, 'Boot Fitting, Binding Mount', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(16, 'EMP016', 'Nicole', 'Chen', 'nicole.c@snowskis.com', '+1-530-555-1016', '2017-10-15', NULL, 'Store Manager', 'Retail', 6, NULL, 35.00, 0.02, TRUE, 'Boot Fitting, Ski Tuning', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(17, 'EMP017', 'Kevin', 'OBrien', 'kevin.o@snowskis.com', '+1-206-555-1017', '2014-07-01', NULL, 'Store Manager', 'Retail', 7, NULL, 33.00, 0.02, TRUE, 'Boot Fitting', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(18, 'EMP018', 'Sarah', 'Mitchell', 'sarah.m@snowskis.com', '+1-307-555-1018', '2020-11-15', NULL, 'Store Manager', 'Retail', 8, NULL, 34.00, 0.02, TRUE, 'Boot Fitting, Binding Mount', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(19, 'EMP019', 'Michael', 'Brown', 'michael.b@snowskis.com', '+1-802-555-1019', '2013-09-01', NULL, 'Store Manager', 'Retail', 9, NULL, 36.00, 0.02, TRUE, 'Boot Fitting, Binding Mount, Ski Tuning', TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(20, 'EMP020', 'Operations', 'Team', 'ops@snowskis.com', '+1-775-555-1020', '2010-01-01', NULL, 'Warehouse Manager', 'Operations', 10, NULL, 28.00, 0.00, FALSE, NULL, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP());

-- ----------------------------------------------------------------------------
-- POPULATE DIM_PRODUCT (Skis, snowboards, gear, apparel)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.DIM_PRODUCT VALUES
-- SKIS (Products 1-25)
(1, 'SKI001', 'Rossignol Experience 82 Ti', 'Versatile all-mountain ski with titanium reinforcement for powerful carving', 'Skis', 'All-Mountain', 'Rossignol', 1, 2025, '170cm', 'Black/Yellow', 'Unisex', 'Intermediate', 385.00, 699.99, 799.99, 1.85, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(2, 'SKI002', 'Rossignol Experience 82 Ti', 'Versatile all-mountain ski with titanium reinforcement for powerful carving', 'Skis', 'All-Mountain', 'Rossignol', 1, 2025, '176cm', 'Black/Yellow', 'Unisex', 'Intermediate', 385.00, 699.99, 799.99, 1.95, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(3, 'SKI003', 'Salomon QST 98', 'Freeride ski for powder and off-piste adventures', 'Skis', 'Powder', 'Salomon', 2, 2025, '172cm', 'Blue/Orange', 'Unisex', 'Advanced', 425.00, 749.99, 849.99, 2.10, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(4, 'SKI004', 'Salomon QST 98', 'Freeride ski for powder and off-piste adventures', 'Skis', 'Powder', 'Salomon', 2, 2025, '180cm', 'Blue/Orange', 'Unisex', 'Advanced', 425.00, 749.99, 849.99, 2.20, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(5, 'SKI005', 'Atomic Redster X9S', 'Race-inspired performance ski for aggressive skiers', 'Skis', 'Racing', 'Atomic', 4, 2025, '168cm', 'Red/White', 'Unisex', 'Expert', 520.00, 899.99, 999.99, 1.75, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(6, 'SKI006', 'K2 Mindbender 90C', 'All-mountain charger with carbon construction', 'Skis', 'All-Mountain', 'K2', 5, 2025, '170cm', 'Green/Black', 'Unisex', 'Intermediate', 365.00, 649.99, 749.99, 1.80, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(7, 'SKI007', 'K2 Mindbender 90C', 'All-mountain charger with carbon construction', 'Skis', 'All-Mountain', 'K2', 5, 2025, '177cm', 'Green/Black', 'Unisex', 'Intermediate', 365.00, 649.99, 749.99, 1.90, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(8, 'SKI008', 'Nordica Enforcer 94', 'Powerful all-mountain ski for advanced skiers', 'Skis', 'All-Mountain', 'Nordica', 6, 2025, '172cm', 'Blue/Red', 'Unisex', 'Advanced', 440.00, 799.99, 899.99, 2.05, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(9, 'SKI009', 'Rossignol Rallybird 92', 'Womens all-mountain ski with forgiving flex', 'Skis', 'All-Mountain', 'Rossignol', 1, 2025, '160cm', 'Teal/White', 'Womens', 'Intermediate', 345.00, 599.99, 699.99, 1.55, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(10, 'SKI010', 'Salomon Stance 84', 'Entry-level all-mountain ski for progressing skiers', 'Skis', 'All-Mountain', 'Salomon', 2, 2025, '168cm', 'Black/Blue', 'Unisex', 'Beginner', 275.00, 499.99, 599.99, 1.70, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
-- SNOWBOARDS (Products 11-20)
(11, 'SNB001', 'Burton Custom Flying V', 'Legendary all-mountain freestyle board', 'Snowboards', 'All-Mountain', 'Burton', 3, 2025, '158cm', 'Multi', 'Unisex', 'Intermediate', 320.00, 599.99, 679.99, 2.85, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(12, 'SNB002', 'Burton Custom Flying V', 'Legendary all-mountain freestyle board', 'Snowboards', 'All-Mountain', 'Burton', 3, 2025, '154cm', 'Multi', 'Unisex', 'Intermediate', 320.00, 599.99, 679.99, 2.70, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(13, 'SNB003', 'K2 Raygun Pop', 'Versatile all-terrain board with playful feel', 'Snowboards', 'All-Mountain', 'K2', 5, 2025, '156cm', 'Black/Red', 'Unisex', 'Intermediate', 285.00, 499.99, 569.99, 2.75, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(14, 'SNB004', 'Burton Process', 'Park and freestyle focused board', 'Snowboards', 'Park', 'Burton', 3, 2025, '155cm', 'Blue/Black', 'Unisex', 'Advanced', 340.00, 629.99, 719.99, 2.65, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(15, 'SNB005', 'Salomon Assassin', 'All-mountain freestyle with medium flex', 'Snowboards', 'All-Mountain', 'Salomon', 2, 2025, '158cm', 'Green/Black', 'Unisex', 'Intermediate', 295.00, 549.99, 629.99, 2.80, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(16, 'SNB006', 'Burton Feelgood', 'High-performance womens all-mountain board', 'Snowboards', 'All-Mountain', 'Burton', 3, 2025, '149cm', 'White/Purple', 'Womens', 'Advanced', 355.00, 649.99, 749.99, 2.45, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(17, 'SNB007', 'K2 Afterblack', 'Powder focused board with setback stance', 'Snowboards', 'Powder', 'K2', 5, 2025, '159cm', 'Black/White', 'Unisex', 'Advanced', 345.00, 599.99, 689.99, 2.90, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(18, 'SNB008', 'Burton Ripcord', 'Beginner-friendly catch-free board', 'Snowboards', 'All-Mountain', 'Burton', 3, 2025, '150cm', 'Blue/White', 'Unisex', 'Beginner', 185.00, 349.99, 399.99, 2.50, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(19, 'SNB009', 'Burton Ripcord', 'Beginner-friendly catch-free board', 'Snowboards', 'All-Mountain', 'Burton', 3, 2025, '156cm', 'Blue/White', 'Unisex', 'Beginner', 185.00, 349.99, 399.99, 2.60, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(20, 'SNB010', 'Salomon Dancehaul', 'Freestyle powder board for deep days', 'Snowboards', 'Powder', 'Salomon', 2, 2025, '157cm', 'Yellow/Black', 'Unisex', 'Advanced', 365.00, 649.99, 749.99, 2.85, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
-- BOOTS (Products 21-35)
(21, 'BOT001', 'Salomon S/Pro 100', 'All-mountain ski boot with customizable fit', 'Boots', 'Ski Boots', 'Salomon', 2, 2025, '26.5', 'Black/Red', 'Mens', 'Intermediate', 265.00, 449.99, 499.99, 1.95, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(22, 'BOT002', 'Salomon S/Pro 100', 'All-mountain ski boot with customizable fit', 'Boots', 'Ski Boots', 'Salomon', 2, 2025, '27.5', 'Black/Red', 'Mens', 'Intermediate', 265.00, 449.99, 499.99, 2.05, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(23, 'BOT003', 'Salomon S/Pro 100', 'All-mountain ski boot with customizable fit', 'Boots', 'Ski Boots', 'Salomon', 2, 2025, '28.5', 'Black/Red', 'Mens', 'Intermediate', 265.00, 449.99, 499.99, 2.15, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(24, 'BOT004', 'Atomic Hawx Ultra 120', 'Lightweight high-performance boot', 'Boots', 'Ski Boots', 'Atomic', 4, 2025, '26.5', 'Black/White', 'Mens', 'Advanced', 345.00, 599.99, 699.99, 1.85, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(25, 'BOT005', 'Rossignol Pure Pro 80', 'Womens all-mountain boot with comfort focus', 'Boots', 'Ski Boots', 'Rossignol', 1, 2025, '24.5', 'White/Blue', 'Womens', 'Intermediate', 225.00, 399.99, 449.99, 1.70, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(26, 'BOT006', 'Nordica Speedmachine 110', 'Powerful all-mountain boot', 'Boots', 'Ski Boots', 'Nordica', 6, 2025, '27.5', 'Black/Red', 'Mens', 'Advanced', 315.00, 549.99, 649.99, 2.00, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(27, 'BOT007', 'Burton Ion BOA', 'Premium responsive snowboard boot', 'Boots', 'Snowboard Boots', 'Burton', 3, 2025, '10', 'Black', 'Mens', 'Advanced', 285.00, 499.99, 579.99, 1.45, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(28, 'BOT008', 'Burton Ion BOA', 'Premium responsive snowboard boot', 'Boots', 'Snowboard Boots', 'Burton', 3, 2025, '11', 'Black', 'Mens', 'Advanced', 285.00, 499.99, 579.99, 1.55, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(29, 'BOT009', 'Burton Ruler BOA', 'Versatile medium-flex snowboard boot', 'Boots', 'Snowboard Boots', 'Burton', 3, 2025, '9', 'Black/Gray', 'Mens', 'Intermediate', 195.00, 349.99, 399.99, 1.35, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(30, 'BOT010', 'Burton Ruler BOA', 'Versatile medium-flex snowboard boot', 'Boots', 'Snowboard Boots', 'Burton', 3, 2025, '10', 'Black/Gray', 'Mens', 'Intermediate', 195.00, 349.99, 399.99, 1.40, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(31, 'BOT011', 'Burton Limelight BOA', 'Womens all-mountain snowboard boot', 'Boots', 'Snowboard Boots', 'Burton', 3, 2025, '7', 'White/Gray', 'Womens', 'Intermediate', 205.00, 369.99, 419.99, 1.20, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(32, 'BOT012', 'K2 Rental Boot', 'Durable rental ski boot', 'Boots', 'Ski Boots', 'K2', 5, 2025, '26.5', 'Black', 'Unisex', 'Beginner', 125.00, 199.99, 249.99, 2.10, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(33, 'BOT013', 'K2 Rental Boot', 'Durable rental ski boot', 'Boots', 'Ski Boots', 'K2', 5, 2025, '27.5', 'Black', 'Unisex', 'Beginner', 125.00, 199.99, 249.99, 2.20, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(34, 'BOT014', 'K2 Rental Boot', 'Durable rental ski boot', 'Boots', 'Ski Boots', 'K2', 5, 2025, '28.5', 'Black', 'Unisex', 'Beginner', 125.00, 199.99, 249.99, 2.30, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(35, 'BOT015', 'Burton Moto BOA', 'Entry-level snowboard boot', 'Boots', 'Snowboard Boots', 'Burton', 3, 2025, '10', 'Black', 'Mens', 'Beginner', 135.00, 249.99, 289.99, 1.30, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
-- BINDINGS (Products 36-45)
(36, 'BND001', 'Salomon Warden 11 MNC', 'All-mountain binding with multi-norm compatibility', 'Bindings', 'Ski Bindings', 'Salomon', 2, 2025, 'L', 'Black/White', 'Unisex', 'Intermediate', 145.00, 279.99, 319.99, 1.15, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(37, 'BND002', 'Atomic Warden 13 MNC', 'High-performance all-mountain binding', 'Bindings', 'Ski Bindings', 'Atomic', 4, 2025, 'L', 'Black/Red', 'Unisex', 'Advanced', 185.00, 349.99, 399.99, 1.25, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(38, 'BND003', 'Rossignol Axial3 120 MNC', 'Race-level binding with elasticity', 'Bindings', 'Ski Bindings', 'Rossignol', 1, 2025, 'L', 'Black', 'Unisex', 'Expert', 265.00, 479.99, 549.99, 1.35, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(39, 'BND004', 'K2 Rental Binding', 'Durable beginner rental binding', 'Bindings', 'Ski Bindings', 'K2', 5, 2025, 'L', 'Black', 'Unisex', 'Beginner', 85.00, 149.99, 179.99, 1.05, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(40, 'BND005', 'Burton Cartel X', 'Responsive all-mountain snowboard binding', 'Bindings', 'Snowboard Bindings', 'Burton', 3, 2025, 'L', 'Black', 'Unisex', 'Advanced', 175.00, 329.99, 379.99, 0.95, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(41, 'BND006', 'Burton Cartel X', 'Responsive all-mountain snowboard binding', 'Bindings', 'Snowboard Bindings', 'Burton', 3, 2025, 'M', 'Black', 'Unisex', 'Advanced', 175.00, 329.99, 379.99, 0.90, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(42, 'BND007', 'Burton Mission', 'Versatile all-mountain binding', 'Bindings', 'Snowboard Bindings', 'Burton', 3, 2025, 'L', 'Black/Red', 'Unisex', 'Intermediate', 135.00, 249.99, 289.99, 0.85, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(43, 'BND008', 'Burton Mission', 'Versatile all-mountain binding', 'Bindings', 'Snowboard Bindings', 'Burton', 3, 2025, 'M', 'Black/Red', 'Unisex', 'Intermediate', 135.00, 249.99, 289.99, 0.80, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(44, 'BND009', 'K2 Sonic', 'Entry-level snowboard binding', 'Bindings', 'Snowboard Bindings', 'K2', 5, 2025, 'L', 'Black', 'Unisex', 'Beginner', 95.00, 179.99, 209.99, 0.75, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(45, 'BND010', 'Burton Citizen', 'Womens all-mountain binding', 'Bindings', 'Snowboard Bindings', 'Burton', 3, 2025, 'M', 'White/Blue', 'Womens', 'Intermediate', 125.00, 229.99, 269.99, 0.70, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
-- APPAREL (Products 46-65)
(46, 'APP001', 'The North Face Freedom Insulated Jacket', 'Waterproof insulated ski jacket', 'Apparel', 'Jackets', 'The North Face', 7, 2025, 'L', 'Black', 'Mens', NULL, 145.00, 299.99, 349.99, 0.95, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(47, 'APP002', 'The North Face Freedom Insulated Jacket', 'Waterproof insulated ski jacket', 'Apparel', 'Jackets', 'The North Face', 7, 2025, 'M', 'Black', 'Mens', NULL, 145.00, 299.99, 349.99, 0.90, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(48, 'APP003', 'The North Face Freedom Insulated Jacket', 'Waterproof insulated ski jacket', 'Apparel', 'Jackets', 'The North Face', 7, 2025, 'L', 'Blue', 'Mens', NULL, 145.00, 299.99, 349.99, 0.95, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(49, 'APP004', 'Patagonia Powder Town Jacket', 'Sustainable waterproof shell', 'Apparel', 'Jackets', 'Patagonia', 8, 2025, 'M', 'Green', 'Mens', NULL, 225.00, 449.99, 499.99, 0.75, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(50, 'APP005', 'Patagonia Powder Town Jacket', 'Sustainable waterproof shell', 'Apparel', 'Jackets', 'Patagonia', 8, 2025, 'L', 'Green', 'Mens', NULL, 225.00, 449.99, 499.99, 0.80, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(51, 'APP006', 'The North Face Lenado Jacket', 'Womens insulated ski jacket', 'Apparel', 'Jackets', 'The North Face', 7, 2025, 'M', 'White', 'Womens', NULL, 155.00, 319.99, 369.99, 0.80, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(52, 'APP007', 'The North Face Lenado Jacket', 'Womens insulated ski jacket', 'Apparel', 'Jackets', 'The North Face', 7, 2025, 'S', 'Pink', 'Womens', NULL, 155.00, 319.99, 369.99, 0.75, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(53, 'APP008', 'Burton AK GORE-TEX Cyclic Pant', 'Premium waterproof ski/snowboard pant', 'Apparel', 'Pants', 'Burton', 3, 2025, 'L', 'Black', 'Mens', NULL, 185.00, 349.99, 399.99, 0.65, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(54, 'APP009', 'Burton AK GORE-TEX Cyclic Pant', 'Premium waterproof ski/snowboard pant', 'Apparel', 'Pants', 'Burton', 3, 2025, 'M', 'Black', 'Mens', NULL, 185.00, 349.99, 399.99, 0.60, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(55, 'APP010', 'The North Face Freedom Pant', 'Waterproof insulated ski pant', 'Apparel', 'Pants', 'The North Face', 7, 2025, 'L', 'Black', 'Mens', NULL, 95.00, 199.99, 229.99, 0.70, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(56, 'APP011', 'The North Face Freedom Pant', 'Waterproof insulated ski pant', 'Apparel', 'Pants', 'The North Face', 7, 2025, 'M', 'Black', 'Mens', NULL, 95.00, 199.99, 229.99, 0.65, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(57, 'APP012', 'Patagonia Insulated Snowbelle Pant', 'Womens insulated ski pant', 'Apparel', 'Pants', 'Patagonia', 8, 2025, 'M', 'Black', 'Womens', NULL, 135.00, 279.99, 319.99, 0.55, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(58, 'APP013', 'Burton Base Layer Set', 'Moisture-wicking base layer', 'Apparel', 'Base Layers', 'Burton', 3, 2025, 'L', 'Black', 'Mens', NULL, 45.00, 89.99, 109.99, 0.25, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(59, 'APP014', 'Burton Base Layer Set', 'Moisture-wicking base layer', 'Apparel', 'Base Layers', 'Burton', 3, 2025, 'M', 'Black', 'Mens', NULL, 45.00, 89.99, 109.99, 0.22, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(60, 'APP015', 'The North Face Etip Gloves', 'Touchscreen compatible ski gloves', 'Apparel', 'Gloves', 'The North Face', 7, 2025, 'L', 'Black', 'Unisex', NULL, 25.00, 55.00, 65.00, 0.15, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(61, 'APP016', 'The North Face Etip Gloves', 'Touchscreen compatible ski gloves', 'Apparel', 'Gloves', 'The North Face', 7, 2025, 'M', 'Black', 'Unisex', NULL, 25.00, 55.00, 65.00, 0.13, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(62, 'APP017', 'Burton GORE-TEX Gloves', 'Waterproof insulated gloves', 'Apparel', 'Gloves', 'Burton', 3, 2025, 'L', 'Black', 'Mens', NULL, 55.00, 109.99, 129.99, 0.20, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(63, 'APP018', 'Burton Merino Wool Socks', 'Warm merino ski socks', 'Apparel', 'Socks', 'Burton', 3, 2025, 'L', 'Black', 'Unisex', NULL, 12.00, 29.99, 34.99, 0.08, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(64, 'APP019', 'Burton Merino Wool Socks', 'Warm merino ski socks', 'Apparel', 'Socks', 'Burton', 3, 2025, 'M', 'Black', 'Unisex', NULL, 12.00, 29.99, 34.99, 0.07, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(65, 'APP020', 'Patagonia Fleece Mid-Layer', 'Warm fleece jacket', 'Apparel', 'Mid Layers', 'Patagonia', 8, 2025, 'L', 'Blue', 'Mens', NULL, 75.00, 159.99, 179.99, 0.45, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
-- ACCESSORIES (Products 66-80)
(66, 'ACC001', 'Oakley Flight Deck L Goggles', 'Premium frameless ski goggles', 'Accessories', 'Goggles', 'Oakley', 9, 2025, 'L', 'Matte Black', 'Unisex', NULL, 125.00, 264.00, 304.00, 0.22, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(67, 'ACC002', 'Oakley Flight Deck L Goggles', 'Premium frameless ski goggles', 'Accessories', 'Goggles', 'Oakley', 9, 2025, 'L', 'Factory Pilot', 'Unisex', NULL, 135.00, 288.00, 328.00, 0.22, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(68, 'ACC003', 'Smith I/O MAG Goggles', 'Quick-change lens ski goggles', 'Accessories', 'Goggles', 'Smith', 10, 2025, 'M', 'Black', 'Unisex', NULL, 145.00, 300.00, 350.00, 0.24, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(69, 'ACC004', 'Smith Squad MAG Goggles', 'Mid-range quick-change goggles', 'Accessories', 'Goggles', 'Smith', 10, 2025, 'M', 'White', 'Unisex', NULL, 95.00, 200.00, 240.00, 0.21, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(70, 'ACC005', 'Smith Vantage MIPS Helmet', 'Premium ski helmet with MIPS', 'Accessories', 'Helmets', 'Smith', 10, 2025, 'L', 'Matte Black', 'Unisex', NULL, 145.00, 280.00, 320.00, 0.65, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(71, 'ACC006', 'Smith Vantage MIPS Helmet', 'Premium ski helmet with MIPS', 'Accessories', 'Helmets', 'Smith', 10, 2025, 'M', 'Matte Black', 'Unisex', NULL, 145.00, 280.00, 320.00, 0.60, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(72, 'ACC007', 'Oakley MOD5 MIPS Helmet', 'High-performance ski helmet', 'Accessories', 'Helmets', 'Oakley', 9, 2025, 'L', 'Blackout', 'Unisex', NULL, 155.00, 300.00, 350.00, 0.68, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(73, 'ACC008', 'Smith Holt Helmet', 'Entry-level ski helmet', 'Accessories', 'Helmets', 'Smith', 10, 2025, 'L', 'Matte Black', 'Unisex', NULL, 45.00, 90.00, 110.00, 0.55, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(74, 'ACC009', 'Smith Holt Helmet', 'Entry-level ski helmet', 'Accessories', 'Helmets', 'Smith', 10, 2025, 'M', 'Matte Black', 'Unisex', NULL, 45.00, 90.00, 110.00, 0.50, TRUE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(75, 'ACC010', 'Burton Ski/Board Bag', '166cm padded board bag', 'Accessories', 'Bags', 'Burton', 3, 2025, '166cm', 'Black', 'Unisex', NULL, 55.00, 109.99, 129.99, 1.20, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(76, 'ACC011', 'Dakine Boot Bag', 'Ski boot travel bag', 'Accessories', 'Bags', 'K2', 5, 2025, 'One Size', 'Black', 'Unisex', NULL, 25.00, 54.99, 64.99, 0.45, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(77, 'ACC012', 'Swix Ski Wax Kit', 'Complete tuning wax kit', 'Accessories', 'Tuning', 'K2', 5, 2025, 'Kit', 'Multi', 'Unisex', NULL, 35.00, 79.99, 94.99, 0.85, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(78, 'ACC013', 'Burton Spine Protector', 'Back protector for snowboarding', 'Accessories', 'Protection', 'Burton', 3, 2025, 'L', 'Black', 'Unisex', NULL, 65.00, 129.99, 149.99, 0.55, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(79, 'ACC014', 'Hand Warmers 10-Pack', 'Disposable hand warmers', 'Accessories', 'Warmers', 'K2', 5, 2025, 'Pack', 'N/A', 'Unisex', NULL, 5.00, 14.99, 17.99, 0.15, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(80, 'ACC015', 'Ski Strap Set', 'Velcro ski carrying straps', 'Accessories', 'Accessories', 'K2', 5, 2025, 'Set', 'Black', 'Unisex', NULL, 4.00, 12.99, 15.99, 0.05, FALSE, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP());

-- ----------------------------------------------------------------------------
-- POPULATE DIM_PROMOTION (Seasonal promotions and sales events)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.DIM_PROMOTION VALUES
(1, 'PROMO001', 'Labor Day Weekend Sale', 'Early season kickoff sale', 'Seasonal Sale', 'Percentage', 15.00, 100.00, '2025-08-29', '2025-09-02', 'ALL', 'ALL', 'Email', 25000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(2, 'PROMO002', 'Fall Preseason Special', 'Get ready for ski season', 'Seasonal Sale', 'Percentage', 10.00, 200.00, '2025-09-15', '2025-10-15', 'ALL', 'ALL', 'Web', 15000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(3, 'PROMO003', 'Black Friday Blowout', 'Biggest sale of the year', 'Holiday', 'Percentage', 30.00, 50.00, '2025-11-28', '2025-12-01', 'ALL', 'ALL', 'Email', 75000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(4, 'PROMO004', 'Cyber Monday Deals', 'Online exclusive discounts', 'Holiday', 'Percentage', 25.00, 75.00, '2025-12-01', '2025-12-02', 'ALL', 'ALL', 'Web', 50000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(5, 'PROMO005', 'Holiday Gift Guide Sale', 'Perfect gifts for skiers', 'Holiday', 'Percentage', 15.00, 100.00, '2025-12-10', '2025-12-24', 'Accessories', 'ALL', 'Social', 30000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(6, 'PROMO006', 'New Years Clearance', 'Year-end inventory clearance', 'Clearance', 'Percentage', 40.00, 50.00, '2025-12-26', '2026-01-05', 'ALL', 'ALL', 'In-Store', 40000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(7, 'PROMO007', 'MLK Day Sale', 'Mid-season savings', 'Holiday', 'Percentage', 20.00, 100.00, '2026-01-17', '2026-01-20', 'ALL', 'ALL', 'Email', 20000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(8, 'PROMO008', 'Platinum Member Exclusive', 'VIP early access to spring gear', 'Loyalty', 'Percentage', 25.00, 150.00, '2026-01-15', '2026-01-31', 'ALL', 'Platinum', 'Email', 10000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(9, 'PROMO009', 'Presidents Day Sale', 'Winter is still here savings', 'Holiday', 'Percentage', 20.00, 75.00, '2026-02-14', '2026-02-17', 'ALL', 'ALL', 'Email', 25000.00, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(10, 'PROMO010', 'Spring Clearance', 'End of season blowout', 'Clearance', 'Percentage', 50.00, 25.00, '2026-03-15', '2026-04-15', 'Skis', 'ALL', 'In-Store', 35000.00, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(11, 'PROMO011', 'Spring Clearance - Boards', 'End of season snowboard sale', 'Clearance', 'Percentage', 50.00, 25.00, '2026-03-15', '2026-04-15', 'Snowboards', 'ALL', 'In-Store', 30000.00, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(12, 'PROMO012', 'Gold Member Appreciation', 'Thank you to loyal customers', 'Loyalty', 'Percentage', 15.00, 100.00, '2026-04-01', '2026-04-30', 'ALL', 'Gold', 'Email', 15000.00, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(13, 'PROMO013', 'Bundle and Save', 'Buy ski + binding combo save 20%', 'Bundle', 'Percentage', 20.00, 500.00, '2025-10-01', '2025-12-31', 'Skis', 'ALL', 'In-Store', 20000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(14, 'PROMO014', 'First Purchase Discount', 'New customer welcome offer', 'Loyalty', 'Fixed Amount', 50.00, 200.00, '2025-08-01', '2026-05-31', 'ALL', 'Bronze', 'Web', 50000.00, TRUE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP()),
(15, 'PROMO015', 'Flash Sale - Storm Alert', 'Big storm coming - gear up!', 'Seasonal Sale', 'Percentage', 25.00, 50.00, '2026-01-08', '2026-01-10', 'ALL', 'ALL', 'Social', 15000.00, FALSE, CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP());

-- ----------------------------------------------------------------------------
-- POPULATE DIM_CUSTOMER (Sample customer base)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.DIM_CUSTOMER
WITH customer_data AS (
    SELECT 
        ROW_NUMBER() OVER (ORDER BY RANDOM()) AS rn,
        first_names.name AS first_name,
        last_names.name AS last_name
    FROM (
        SELECT * FROM (VALUES 
            ('James'),('John'),('Robert'),('Michael'),('David'),('William'),('Richard'),('Joseph'),('Thomas'),('Christopher'),
            ('Charles'),('Daniel'),('Matthew'),('Anthony'),('Mark'),('Donald'),('Steven'),('Paul'),('Andrew'),('Joshua'),
            ('Mary'),('Patricia'),('Jennifer'),('Linda'),('Barbara'),('Elizabeth'),('Susan'),('Jessica'),('Sarah'),('Karen'),
            ('Lisa'),('Nancy'),('Betty'),('Margaret'),('Sandra'),('Ashley'),('Kimberly'),('Emily'),('Donna'),('Michelle'),
            ('Ryan'),('Brian'),('Eric'),('Kevin'),('Jason'),('Tyler'),('Brandon'),('Justin'),('Aaron'),('Nicholas'),
            ('Amanda'),('Melissa'),('Stephanie'),('Nicole'),('Heather'),('Rachel'),('Samantha'),('Katherine'),('Christine'),('Lauren')
        ) AS t(name)
    ) first_names
    CROSS JOIN (
        SELECT * FROM (VALUES 
            ('Smith'),('Johnson'),('Williams'),('Brown'),('Jones'),('Garcia'),('Miller'),('Davis'),('Rodriguez'),('Martinez'),
            ('Hernandez'),('Lopez'),('Gonzalez'),('Wilson'),('Anderson'),('Thomas'),('Taylor'),('Moore'),('Jackson'),('Martin'),
            ('Lee'),('Perez'),('Thompson'),('White'),('Harris'),('Sanchez'),('Clark'),('Ramirez'),('Lewis'),('Robinson'),
            ('Walker'),('Young'),('Allen'),('King'),('Wright'),('Scott'),('Torres'),('Nguyen'),('Hill'),('Flores'),
            ('Green'),('Adams'),('Nelson'),('Baker'),('Hall'),('Rivera'),('Campbell'),('Mitchell'),('Carter'),('Roberts')
        ) AS t(name)
    ) last_names
    LIMIT 500
)
SELECT 
    rn AS CUSTOMER_KEY,
    'CUST' || LPAD(rn::VARCHAR, 6, '0') AS CUSTOMER_ID,
    first_name AS FIRST_NAME,
    last_name AS LAST_NAME,
    LOWER(first_name) || '.' || LOWER(last_name) || rn || '@email.com' AS EMAIL,
    '+1-' || (300 + MOD(rn, 700))::VARCHAR || '-555-' || LPAD((1000 + MOD(rn * 7, 9000))::VARCHAR, 4, '0') AS PHONE,
    (100 + MOD(rn * 13, 9900))::VARCHAR || ' ' || 
        CASE MOD(rn, 10) WHEN 0 THEN 'Main' WHEN 1 THEN 'Oak' WHEN 2 THEN 'Pine' WHEN 3 THEN 'Maple' WHEN 4 THEN 'Cedar' 
                        WHEN 5 THEN 'Elm' WHEN 6 THEN 'Park' WHEN 7 THEN 'Lake' WHEN 8 THEN 'Mountain' ELSE 'Valley' END || ' ' ||
        CASE MOD(rn, 5) WHEN 0 THEN 'Street' WHEN 1 THEN 'Avenue' WHEN 2 THEN 'Drive' WHEN 3 THEN 'Road' ELSE 'Lane' END AS ADDRESS_LINE1,
    CASE WHEN MOD(rn, 10) = 0 THEN 'Apt ' || MOD(rn, 500)::VARCHAR ELSE NULL END AS ADDRESS_LINE2,
    CASE MOD(rn, 20) 
        WHEN 0 THEN 'Denver' WHEN 1 THEN 'Salt Lake City' WHEN 2 THEN 'Seattle' WHEN 3 THEN 'Portland' WHEN 4 THEN 'San Francisco'
        WHEN 5 THEN 'Los Angeles' WHEN 6 THEN 'Phoenix' WHEN 7 THEN 'Boise' WHEN 8 THEN 'Reno' WHEN 9 THEN 'Albuquerque'
        WHEN 10 THEN 'Boulder' WHEN 11 THEN 'Park City' WHEN 12 THEN 'Aspen' WHEN 13 THEN 'Jackson' WHEN 14 THEN 'Burlington'
        WHEN 15 THEN 'Boston' WHEN 16 THEN 'New York' WHEN 17 THEN 'Chicago' WHEN 18 THEN 'Minneapolis' ELSE 'Austin'
    END AS CITY,
    CASE MOD(rn, 20)
        WHEN 0 THEN 'Colorado' WHEN 1 THEN 'Utah' WHEN 2 THEN 'Washington' WHEN 3 THEN 'Oregon' WHEN 4 THEN 'California'
        WHEN 5 THEN 'California' WHEN 6 THEN 'Arizona' WHEN 7 THEN 'Idaho' WHEN 8 THEN 'Nevada' WHEN 9 THEN 'New Mexico'
        WHEN 10 THEN 'Colorado' WHEN 11 THEN 'Utah' WHEN 12 THEN 'Colorado' WHEN 13 THEN 'Wyoming' WHEN 14 THEN 'Vermont'
        WHEN 15 THEN 'Massachusetts' WHEN 16 THEN 'New York' WHEN 17 THEN 'Illinois' WHEN 18 THEN 'Minnesota' ELSE 'Texas'
    END AS STATE,
    LPAD((10000 + MOD(rn * 17, 90000))::VARCHAR, 5, '0') AS POSTAL_CODE,
    'USA' AS COUNTRY,
    DATEADD(day, -1 * (6570 + MOD(rn * 23, 18250)), CURRENT_DATE()) AS DATE_OF_BIRTH,
    CASE WHEN MOD(rn, 3) = 0 THEN 'Female' WHEN MOD(rn, 3) = 1 THEN 'Male' ELSE 'Not Specified' END AS GENDER,
    CASE 
        WHEN MOD(rn, 100) < 5 THEN 'Platinum'
        WHEN MOD(rn, 100) < 20 THEN 'Gold'
        WHEN MOD(rn, 100) < 50 THEN 'Silver'
        ELSE 'Bronze'
    END AS LOYALTY_TIER,
    CASE 
        WHEN MOD(rn, 100) < 5 THEN 5000 + MOD(rn * 31, 15000)
        WHEN MOD(rn, 100) < 20 THEN 2000 + MOD(rn * 31, 3000)
        WHEN MOD(rn, 100) < 50 THEN 500 + MOD(rn * 31, 1500)
        ELSE MOD(rn * 31, 500)
    END AS LOYALTY_POINTS,
    CASE MOD(rn, 5) 
        WHEN 0 THEN 'Online' WHEN 1 THEN 'In-Store' WHEN 2 THEN 'Referral' WHEN 3 THEN 'Social Media' ELSE 'Online'
    END AS ACQUISITION_CHANNEL,
    DATEADD(day, -1 * MOD(rn * 11, 1825), '2025-08-01'::DATE) AS ACQUISITION_DATE,
    CASE MOD(rn, 5) WHEN 0 THEN 'Skiing' WHEN 1 THEN 'Snowboarding' WHEN 2 THEN 'Both' WHEN 3 THEN 'Skiing' ELSE 'Snowboarding' END AS PREFERRED_SPORT,
    CASE MOD(rn, 4) WHEN 0 THEN 'Beginner' WHEN 1 THEN 'Intermediate' WHEN 2 THEN 'Advanced' ELSE 'Expert' END AS SKILL_LEVEL,
    TRUE AS IS_ACTIVE,
    CURRENT_TIMESTAMP() AS CREATED_AT,
    CURRENT_TIMESTAMP() AS UPDATED_AT
FROM customer_data;

-- ----------------------------------------------------------------------------
-- POPULATE FACT_SALES (6 months historical + 3 months future with anomalies)
-- ----------------------------------------------------------------------------
-- This generates realistic sales patterns with:
-- 1. Strong seasonality (peak Dec-Mar, preseason Sep-Nov, low summer)
-- 2. Weekend vs weekday patterns
-- 3. Holiday spikes (Black Friday, Christmas, etc.)
-- 4. Store-specific volumes (flagship stores higher)
-- 5. ANOMALIES:
--    - Jan 8-10, 2026: "Storm Alert Flash Sale" - 3x normal volume
--    - Dec 15, 2025: POS system outage at Vail store - near zero sales
--    - Oct 2025: Competitor closure in Denver area - 40% spike at Denver store
--    - Feb 1, 2026: Data entry error - negative quantities for one transaction
--    - Nov 15, 2025: Viral TikTok video featuring Burton boards - 5x Burton sales
--    - Mar 2026: Unusually warm spring - sales 60% below normal

INSERT INTO SNOWSKIS.ANALYTICS.FACT_SALES
WITH 
-- Generate date range
date_range AS (
    SELECT d.DATE_KEY, d.FULL_DATE, d.DAY_OF_WEEK, d.IS_WEEKEND, d.IS_HOLIDAY, 
           d.IS_PEAK_SKI_SEASON, d.IS_PRESEASON, d.MONTH_NUMBER, d.HOLIDAY_NAME
    FROM SNOWSKIS.ANALYTICS.DIM_DATE d
    WHERE d.FULL_DATE BETWEEN '2025-08-01' AND '2026-05-31'
),
-- Base transaction volume by date (incorporates seasonality)
daily_volume AS (
    SELECT 
        DATE_KEY,
        FULL_DATE,
        DAY_OF_WEEK,
        IS_WEEKEND,
        IS_HOLIDAY,
        HOLIDAY_NAME,
        IS_PEAK_SKI_SEASON,
        IS_PRESEASON,
        MONTH_NUMBER,
        -- Base daily transactions adjusted for season
        CASE 
            -- Peak ski season: high volume
            WHEN IS_PEAK_SKI_SEASON THEN 
                CASE WHEN IS_WEEKEND THEN 45 ELSE 25 END
            -- Preseason: moderate volume  
            WHEN IS_PRESEASON THEN
                CASE WHEN IS_WEEKEND THEN 30 ELSE 18 END
            -- Off season (Apr-Aug): low volume
            ELSE 
                CASE WHEN IS_WEEKEND THEN 12 ELSE 6 END
        END AS base_txn_count,
        -- Holiday multipliers
        CASE
            WHEN HOLIDAY_NAME = 'Black Friday' THEN 5.0
            WHEN HOLIDAY_NAME = 'Thanksgiving' THEN 0.3
            WHEN HOLIDAY_NAME = 'Christmas Eve' THEN 2.5
            WHEN HOLIDAY_NAME = 'Christmas' THEN 0.2
            WHEN HOLIDAY_NAME = 'New Years Eve' THEN 1.5
            WHEN HOLIDAY_NAME = 'New Years Day' THEN 0.8
            WHEN HOLIDAY_NAME IN ('MLK Day', 'Presidents Day', 'Labor Day') THEN 2.0
            ELSE 1.0
        END AS holiday_mult,
        -- ANOMALY: Storm flash sale Jan 8-10
        CASE WHEN FULL_DATE BETWEEN '2026-01-08' AND '2026-01-10' THEN 3.0 ELSE 1.0 END AS storm_mult,
        -- ANOMALY: POS outage at Vail Dec 15
        CASE WHEN FULL_DATE = '2025-12-15' THEN 0.1 ELSE 1.0 END AS vail_outage_mult,
        -- ANOMALY: Competitor closure boost Denver Oct 2025
        CASE WHEN FULL_DATE BETWEEN '2025-10-01' AND '2025-10-31' THEN 1.4 ELSE 1.0 END AS denver_boost_mult,
        -- ANOMALY: Viral TikTok Nov 15 - Burton spike
        CASE WHEN FULL_DATE BETWEEN '2025-11-15' AND '2025-11-20' THEN 5.0 ELSE 1.0 END AS burton_viral_mult,
        -- ANOMALY: Warm March - sales drop
        CASE WHEN FULL_DATE BETWEEN '2026-03-01' AND '2026-03-31' THEN 0.4 ELSE 1.0 END AS warm_march_mult
    FROM date_range
),
-- Expand to individual transactions per store
store_transactions AS (
    SELECT 
        dv.*,
        s.STORE_KEY,
        s.STORE_TYPE,
        -- Store volume multiplier
        CASE s.STORE_TYPE 
            WHEN 'Flagship' THEN 1.5
            WHEN 'Resort' THEN 1.2
            WHEN 'Standard' THEN 1.0
            WHEN 'Outlet' THEN 2.0  -- Online warehouse high volume
        END AS store_mult,
        -- Generate transaction sequence
        seq.seq_num
    FROM daily_volume dv
    CROSS JOIN SNOWSKIS.ANALYTICS.DIM_STORE s
    CROSS JOIN (SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS seq_num FROM TABLE(GENERATOR(ROWCOUNT => 60))) seq
    WHERE s.IS_ACTIVE = TRUE
      AND seq.seq_num <= GREATEST(1, ROUND(
          dv.base_txn_count * dv.holiday_mult * dv.storm_mult * dv.warm_march_mult *
          CASE s.STORE_TYPE 
              WHEN 'Flagship' THEN 1.5
              WHEN 'Resort' THEN 1.2
              WHEN 'Standard' THEN 1.0
              WHEN 'Outlet' THEN 2.0
          END *
          -- Apply store-specific anomalies
          CASE WHEN s.STORE_KEY = 1 AND dv.FULL_DATE = '2025-12-15' THEN 0.1 ELSE 1.0 END *
          CASE WHEN s.STORE_KEY = 4 AND dv.FULL_DATE BETWEEN '2025-10-01' AND '2025-10-31' THEN 1.4 ELSE 1.0 END
      ))
),
-- Assign products and customers to transactions
transaction_details AS (
    SELECT 
        ROW_NUMBER() OVER (ORDER BY st.FULL_DATE, st.STORE_KEY, st.seq_num) AS SALES_KEY,
        'TXN' || LPAD(ROW_NUMBER() OVER (ORDER BY st.FULL_DATE, st.STORE_KEY, st.seq_num)::VARCHAR, 10, '0') AS TRANSACTION_ID,
        1 AS TRANSACTION_LINE,
        st.DATE_KEY,
        -- Assign customer (some transactions are anonymous)
        CASE WHEN UNIFORM(1, 100, RANDOM()) <= 70 
             THEN 1 + MOD(ABS(HASH(st.FULL_DATE || st.STORE_KEY || st.seq_num)), 500) 
             ELSE NULL 
        END AS CUSTOMER_KEY,
        -- Product selection weighted by season and anomalies
        CASE 
            -- Burton viral spike - force Burton products
            WHEN st.FULL_DATE BETWEEN '2025-11-15' AND '2025-11-20' AND UNIFORM(1, 100, RANDOM()) <= 60
            THEN (SELECT PRODUCT_KEY FROM SNOWSKIS.ANALYTICS.DIM_PRODUCT WHERE BRAND = 'Burton' ORDER BY RANDOM() LIMIT 1)
            -- Peak season - more equipment
            WHEN st.IS_PEAK_SKI_SEASON AND UNIFORM(1, 100, RANDOM()) <= 60
            THEN 1 + MOD(ABS(HASH(st.FULL_DATE || st.seq_num || 'peak')), 45)  -- Skis, boards, boots, bindings
            -- Preseason - mix of equipment and apparel
            WHEN st.IS_PRESEASON 
            THEN 1 + MOD(ABS(HASH(st.FULL_DATE || st.seq_num || 'pre')), 65)
            -- Off season - mostly apparel and accessories
            ELSE 46 + MOD(ABS(HASH(st.FULL_DATE || st.seq_num || 'off')), 35)
        END AS PRODUCT_KEY,
        st.STORE_KEY,
        -- Assign employee from that store
        (SELECT EMPLOYEE_KEY FROM SNOWSKIS.ANALYTICS.DIM_EMPLOYEE WHERE STORE_KEY = st.STORE_KEY ORDER BY RANDOM() LIMIT 1) AS EMPLOYEE_KEY,
        -- Assign promotion if applicable
        CASE 
            WHEN st.FULL_DATE BETWEEN '2025-08-29' AND '2025-09-02' THEN 1
            WHEN st.FULL_DATE BETWEEN '2025-09-15' AND '2025-10-15' THEN 2
            WHEN st.FULL_DATE = '2025-11-28' THEN 3
            WHEN st.FULL_DATE BETWEEN '2025-12-01' AND '2025-12-02' THEN 4
            WHEN st.FULL_DATE BETWEEN '2025-12-10' AND '2025-12-24' THEN 5
            WHEN st.FULL_DATE BETWEEN '2025-12-26' AND '2026-01-05' THEN 6
            WHEN st.FULL_DATE BETWEEN '2026-01-17' AND '2026-01-20' THEN 7
            WHEN st.FULL_DATE BETWEEN '2026-01-08' AND '2026-01-10' THEN 15  -- Storm flash sale
            WHEN st.FULL_DATE BETWEEN '2026-02-14' AND '2026-02-17' THEN 9
            WHEN st.FULL_DATE BETWEEN '2026-03-15' AND '2026-04-15' THEN 10
            ELSE NULL
        END AS PROMOTION_KEY,
        st.FULL_DATE,
        st.STORE_TYPE
    FROM store_transactions st
),
-- Add measures
sales_with_measures AS (
    SELECT 
        td.SALES_KEY,
        td.TRANSACTION_ID,
        td.TRANSACTION_LINE,
        td.DATE_KEY,
        td.CUSTOMER_KEY,
        td.PRODUCT_KEY,
        td.STORE_KEY,
        td.EMPLOYEE_KEY,
        td.PROMOTION_KEY,
        -- Quantity (mostly 1, sometimes 2-3 for accessories)
        CASE 
            WHEN p.CATEGORY IN ('Accessories', 'Apparel') AND UNIFORM(1, 100, RANDOM()) <= 30 
            THEN UNIFORM(2, 3, RANDOM())
            ELSE 1
        END AS QUANTITY,
        p.UNIT_PRICE,
        p.UNIT_COST,
        -- Discount based on promotion
        CASE 
            WHEN pr.PROMOTION_KEY IS NOT NULL 
            THEN ROUND(p.UNIT_PRICE * (pr.DISCOUNT_VALUE / 100), 2)
            ELSE 0
        END AS DISCOUNT_AMOUNT,
        td.FULL_DATE,
        td.STORE_TYPE
    FROM transaction_details td
    JOIN SNOWSKIS.ANALYTICS.DIM_PRODUCT p ON td.PRODUCT_KEY = p.PRODUCT_KEY
    LEFT JOIN SNOWSKIS.ANALYTICS.DIM_PROMOTION pr ON td.PROMOTION_KEY = pr.PROMOTION_KEY
)
SELECT 
    SALES_KEY,
    TRANSACTION_ID,
    TRANSACTION_LINE,
    DATE_KEY,
    CUSTOMER_KEY,
    PRODUCT_KEY,
    STORE_KEY,
    EMPLOYEE_KEY,
    PROMOTION_KEY,
    QUANTITY,
    UNIT_PRICE,
    UNIT_COST,
    DISCOUNT_AMOUNT,
    ROUND(UNIT_PRICE * 0.075 * QUANTITY, 2) AS TAX_AMOUNT,
    ROUND(QUANTITY * UNIT_PRICE, 2) AS GROSS_AMOUNT,
    ROUND(QUANTITY * UNIT_PRICE - DISCOUNT_AMOUNT + (UNIT_PRICE * 0.075 * QUANTITY), 2) AS NET_AMOUNT,
    ROUND((QUANTITY * UNIT_PRICE - DISCOUNT_AMOUNT) - (QUANTITY * UNIT_COST), 2) AS PROFIT_AMOUNT,
    CASE MOD(SALES_KEY, 5) 
        WHEN 0 THEN 'Credit' WHEN 1 THEN 'Debit' WHEN 2 THEN 'Credit' WHEN 3 THEN 'Cash' ELSE 'Gift Card'
    END AS PAYMENT_METHOD,
    STORE_TYPE = 'Outlet' AS IS_ONLINE_ORDER,
    CASE STORE_TYPE WHEN 'Outlet' THEN 'Web' ELSE 'In-Store' END AS ORDER_CHANNEL,
    DATEADD(hour, UNIFORM(9, 20, RANDOM()), FULL_DATE::TIMESTAMP_NTZ) AS TRANSACTION_TIMESTAMP,
    CURRENT_TIMESTAMP() AS CREATED_AT
FROM sales_with_measures;

-- ----------------------------------------------------------------------------
-- ANOMALY: Insert data entry error transaction (negative quantity)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.FACT_SALES (
    SALES_KEY, TRANSACTION_ID, TRANSACTION_LINE, DATE_KEY, CUSTOMER_KEY, PRODUCT_KEY,
    STORE_KEY, EMPLOYEE_KEY, PROMOTION_KEY, QUANTITY, UNIT_PRICE, UNIT_COST,
    DISCOUNT_AMOUNT, TAX_AMOUNT, GROSS_AMOUNT, NET_AMOUNT, PROFIT_AMOUNT,
    PAYMENT_METHOD, IS_ONLINE_ORDER, ORDER_CHANNEL, TRANSACTION_TIMESTAMP, CREATED_AT
)
SELECT 
    (SELECT MAX(SALES_KEY) + 1 FROM SNOWSKIS.ANALYTICS.FACT_SALES),
    'TXN-ERROR-001',
    1,
    20260201,
    42,
    11,  -- Burton Custom Flying V
    4,   -- Denver Flagship
    10,
    NULL,
    -2,  -- NEGATIVE QUANTITY - data entry error
    599.99,
    320.00,
    0,
    -89.99,
    -1199.98,
    -1289.97,
    -559.98,
    'Credit',
    FALSE,
    'In-Store',
    '2026-02-01 14:32:00'::TIMESTAMP_NTZ,
    CURRENT_TIMESTAMP();

-- ----------------------------------------------------------------------------
-- POPULATE FACT_INVENTORY (Weekly snapshots)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.FACT_INVENTORY
WITH inventory_dates AS (
    SELECT DISTINCT 
        DATE_KEY,
        FULL_DATE,
        WEEK_OF_YEAR,
        MONTH_NUMBER,
        IS_PEAK_SKI_SEASON,
        IS_PRESEASON
    FROM SNOWSKIS.ANALYTICS.DIM_DATE
    WHERE FULL_DATE BETWEEN '2025-08-01' AND '2026-05-31'
      AND DAY_OF_WEEK = 1  -- Monday snapshots
),
product_store AS (
    SELECT 
        p.PRODUCT_KEY,
        p.UNIT_COST,
        p.CATEGORY,
        s.STORE_KEY,
        s.STORE_TYPE
    FROM SNOWSKIS.ANALYTICS.DIM_PRODUCT p
    CROSS JOIN SNOWSKIS.ANALYTICS.DIM_STORE s
    WHERE p.IS_ACTIVE = TRUE AND s.IS_ACTIVE = TRUE
)
SELECT 
    ROW_NUMBER() OVER (ORDER BY d.DATE_KEY, ps.STORE_KEY, ps.PRODUCT_KEY) AS INVENTORY_KEY,
    d.DATE_KEY,
    ps.PRODUCT_KEY,
    ps.STORE_KEY,
    -- Base quantity varies by store type and season
    GREATEST(0, 
        CASE ps.STORE_TYPE
            WHEN 'Outlet' THEN UNIFORM(20, 100, RANDOM())
            WHEN 'Flagship' THEN UNIFORM(8, 25, RANDOM())
            WHEN 'Resort' THEN UNIFORM(5, 15, RANDOM())
            ELSE UNIFORM(3, 12, RANDOM())
        END +
        -- Seasonal adjustment
        CASE 
            WHEN d.IS_PRESEASON AND ps.CATEGORY IN ('Skis', 'Snowboards', 'Boots') THEN UNIFORM(10, 30, RANDOM())
            WHEN d.IS_PEAK_SKI_SEASON THEN UNIFORM(-5, 5, RANDOM())  -- Stock depleting
            ELSE UNIFORM(-10, 0, RANDOM())  -- End of season low
        END
    ) AS QUANTITY_ON_HAND,
    CASE WHEN d.IS_PRESEASON THEN UNIFORM(5, 20, RANDOM()) ELSE 0 END AS QUANTITY_ON_ORDER,
    UNIFORM(0, 3, RANDOM()) AS QUANTITY_RESERVED,
    GREATEST(0, 
        CASE ps.STORE_TYPE
            WHEN 'Outlet' THEN UNIFORM(15, 95, RANDOM())
            WHEN 'Flagship' THEN UNIFORM(5, 22, RANDOM())
            ELSE UNIFORM(2, 10, RANDOM())
        END
    ) AS QUANTITY_AVAILABLE,
    CASE ps.CATEGORY
        WHEN 'Skis' THEN 5
        WHEN 'Snowboards' THEN 5
        WHEN 'Boots' THEN 8
        WHEN 'Bindings' THEN 6
        WHEN 'Apparel' THEN 10
        ELSE 15
    END AS REORDER_POINT,
    CASE ps.CATEGORY
        WHEN 'Skis' THEN 10
        WHEN 'Snowboards' THEN 10
        WHEN 'Boots' THEN 15
        ELSE 20
    END AS REORDER_QUANTITY,
    ROUND(UNIFORM(5.0, 45.0, RANDOM()), 1) AS DAYS_OF_SUPPLY,
    ROUND(GREATEST(0, 
        CASE ps.STORE_TYPE
            WHEN 'Outlet' THEN UNIFORM(20, 100, RANDOM())
            WHEN 'Flagship' THEN UNIFORM(8, 25, RANDOM())
            ELSE UNIFORM(3, 12, RANDOM())
        END
    ) * ps.UNIT_COST, 2) AS INVENTORY_VALUE,
    DATEADD(hour, 6, d.FULL_DATE::TIMESTAMP_NTZ) AS SNAPSHOT_TIMESTAMP,
    CURRENT_TIMESTAMP() AS CREATED_AT
FROM inventory_dates d
CROSS JOIN product_store ps;

-- ----------------------------------------------------------------------------
-- POPULATE FACT_RETURNS (Product returns with anomalies)
-- ----------------------------------------------------------------------------
INSERT INTO SNOWSKIS.ANALYTICS.FACT_RETURNS
WITH return_candidates AS (
    SELECT 
        fs.SALES_KEY AS ORIGINAL_SALES_KEY,
        fs.DATE_KEY AS ORIGINAL_SALE_DATE_KEY,
        fs.CUSTOMER_KEY,
        fs.PRODUCT_KEY,
        fs.STORE_KEY,
        fs.QUANTITY,
        fs.NET_AMOUNT,
        d.FULL_DATE AS SALE_DATE,
        p.CATEGORY,
        p.PRODUCT_NAME
    FROM SNOWSKIS.ANALYTICS.FACT_SALES fs
    JOIN SNOWSKIS.ANALYTICS.DIM_DATE d ON fs.DATE_KEY = d.DATE_KEY
    JOIN SNOWSKIS.ANALYTICS.DIM_PRODUCT p ON fs.PRODUCT_KEY = p.PRODUCT_KEY
    WHERE fs.QUANTITY > 0  -- Exclude the error record
      AND d.FULL_DATE <= '2026-02-16'  -- Can only return past purchases
),
returns_generated AS (
    SELECT 
        rc.*,
        -- Return happens 3-30 days after purchase
        DATEADD(day, UNIFORM(3, 30, RANDOM()), rc.SALE_DATE) AS RETURN_DATE,
        UNIFORM(1, 100, RANDOM()) AS return_chance
    FROM return_candidates rc
    WHERE 
        -- Base return rate ~5%, higher for boots (sizing issues)
        (rc.CATEGORY = 'Boots' AND UNIFORM(1, 100, RANDOM()) <= 12)
        OR (rc.CATEGORY != 'Boots' AND UNIFORM(1, 100, RANDOM()) <= 5)
        -- ANOMALY: Binding recall in Jan 2026 - spike in Atomic binding returns
        OR (rc.PRODUCT_NAME LIKE '%Atomic%Binding%' 
            AND rc.SALE_DATE BETWEEN '2025-10-01' AND '2025-12-31'
            AND UNIFORM(1, 100, RANDOM()) <= 40)
)
SELECT 
    ROW_NUMBER() OVER (ORDER BY rg.RETURN_DATE, rg.ORIGINAL_SALES_KEY) AS RETURN_KEY,
    'RTN' || LPAD(ROW_NUMBER() OVER (ORDER BY rg.RETURN_DATE)::VARCHAR, 8, '0') AS RETURN_ID,
    1 AS RETURN_LINE,
    rg.ORIGINAL_SALES_KEY,
    TO_NUMBER(TO_CHAR(rg.RETURN_DATE, 'YYYYMMDD')) AS DATE_KEY,
    rg.ORIGINAL_SALE_DATE_KEY,
    rg.CUSTOMER_KEY,
    rg.PRODUCT_KEY,
    rg.STORE_KEY,
    (SELECT EMPLOYEE_KEY FROM SNOWSKIS.ANALYTICS.DIM_EMPLOYEE WHERE STORE_KEY = rg.STORE_KEY ORDER BY RANDOM() LIMIT 1) AS EMPLOYEE_KEY,
    rg.QUANTITY,
    ROUND(rg.NET_AMOUNT / rg.QUANTITY, 2) AS REFUND_AMOUNT,
    CASE 
        WHEN UNIFORM(1, 100, RANDOM()) <= 10 THEN ROUND(rg.NET_AMOUNT * 0.15, 2)  -- 15% restocking fee
        ELSE 0 
    END AS RESTOCKING_FEE,
    ROUND(rg.NET_AMOUNT / rg.QUANTITY, 2) - 
        CASE WHEN UNIFORM(1, 100, RANDOM()) <= 10 THEN ROUND(rg.NET_AMOUNT * 0.15, 2) ELSE 0 END AS NET_REFUND_AMOUNT,
    CASE 
        -- ANOMALY: Binding recall reason
        WHEN rg.PRODUCT_NAME LIKE '%Atomic%Binding%' AND rg.SALE_DATE BETWEEN '2025-10-01' AND '2025-12-31'
        THEN 'Product Recall - Safety Issue'
        WHEN rg.CATEGORY = 'Boots' THEN 
            CASE MOD(rg.ORIGINAL_SALES_KEY, 4) 
                WHEN 0 THEN 'Wrong Size' WHEN 1 THEN 'Poor Fit' WHEN 2 THEN 'Uncomfortable' ELSE 'Changed Mind'
            END
        WHEN rg.CATEGORY IN ('Skis', 'Snowboards') THEN
            CASE MOD(rg.ORIGINAL_SALES_KEY, 5)
                WHEN 0 THEN 'Wrong Length' WHEN 1 THEN 'Changed Mind' WHEN 2 THEN 'Defective' 
                WHEN 3 THEN 'Found Better Price' ELSE 'Not as Expected'
            END
        ELSE
            CASE MOD(rg.ORIGINAL_SALES_KEY, 4)
                WHEN 0 THEN 'Changed Mind' WHEN 1 THEN 'Defective' WHEN 2 THEN 'Wrong Item' ELSE 'Not as Expected'
            END
    END AS RETURN_REASON,
    CASE MOD(rg.ORIGINAL_SALES_KEY, 4)
        WHEN 0 THEN 'New' WHEN 1 THEN 'Like New' WHEN 2 THEN 'Used' ELSE 'New'
    END AS RETURN_CONDITION,
    CASE 
        WHEN UNIFORM(1, 100, RANDOM()) <= 60 THEN 'Refund'
        WHEN UNIFORM(1, 100, RANDOM()) <= 80 THEN 'Exchange'
        ELSE 'Store Credit'
    END AS RETURN_TYPE,
    DATEDIFF(day, rg.SALE_DATE, rg.RETURN_DATE) AS DAYS_SINCE_PURCHASE,
    DATEADD(hour, UNIFORM(10, 18, RANDOM()), rg.RETURN_DATE::TIMESTAMP_NTZ) AS RETURN_TIMESTAMP,
    CURRENT_TIMESTAMP() AS CREATED_AT
FROM returns_generated rg
WHERE rg.RETURN_DATE <= '2026-05-31'
  AND rg.RETURN_DATE <= CURRENT_DATE();

-- ============================================================================
-- DATA ANOMALIES SUMMARY
-- ============================================================================
-- The generated data includes these anomalies for analysis:
--
-- 1. STORM FLASH SALE (Jan 8-10, 2026)
--    - 3x normal sales volume due to "Storm Alert" promotion
--    - Weather-driven demand spike
--
-- 2. POS SYSTEM OUTAGE (Dec 15, 2025)
--    - Vail Village store (STORE_KEY=1) shows near-zero sales
--    - System failure during peak season
--
-- 3. COMPETITOR CLOSURE (Oct 2025)
--    - Denver Flagship (STORE_KEY=4) shows 40% sales increase
--    - Local competitor went out of business
--
-- 4. DATA ENTRY ERROR (Feb 1, 2026)
--    - Transaction TXN-ERROR-001 has negative quantity (-2)
--    - Represents manual entry mistake
--
-- 5. VIRAL TIKTOK (Nov 15-20, 2025)
--    - Burton products show 5x normal sales
--    - Social media driven demand
--
-- 6. WARM MARCH (Mar 2026)
--    - Sales 60% below normal
--    - Unusually warm weather ended ski season early
--
-- 7. BINDING RECALL (Jan 2026)
--    - Atomic binding returns spike 40%
--    - Return reason: "Product Recall - Safety Issue"
--
-- ============================================================================

-- ============================================================================
-- SETUP COMPLETE
-- ============================================================================
-- Data generated:
-- - DIM_DATE: Aug 1, 2025 through May 31, 2026 (304 days)
-- - DIM_SUPPLIER: 10 major ski/snowboard brands
-- - DIM_STORE: 10 locations (resort, flagship, standard, online)
-- - DIM_EMPLOYEE: 20 staff members across stores
-- - DIM_PRODUCT: 80 products (skis, boards, boots, bindings, apparel, accessories)
-- - DIM_PROMOTION: 15 promotional campaigns
-- - DIM_CUSTOMER: 500 customers with varying loyalty tiers
-- - FACT_SALES: ~50,000+ transactions with seasonal patterns and anomalies
-- - FACT_INVENTORY: Weekly snapshots for all product/store combinations
-- - FACT_RETURNS: ~3-5% return rate with recall spike
-- ============================================================================
