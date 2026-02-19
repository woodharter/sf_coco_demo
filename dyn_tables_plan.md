# Dynamic Tables Plan for Snowskis Demo

## Best Candidates for Dynamic Tables

### 1. Replace the Existing Views (Most Natural Fit)

The 3 views already defined are perfect candidates for conversion to dynamic tables:

| Current View | As Dynamic Table | Benefit |
|--------------|------------------|---------|
| `V_DAILY_SALES_SUMMARY` | `DT_DAILY_SALES_SUMMARY` | Pre-computed daily aggregates, incremental refresh |
| `V_PRODUCT_PERFORMANCE` | `DT_PRODUCT_PERFORMANCE` | Faster product analytics queries |
| `V_CUSTOMER_LIFETIME_VALUE` | `DT_CUSTOMER_LIFETIME_VALUE` | Pre-computed CLV without expensive joins |

These currently compute on every query - dynamic tables would materialize them with automatic refresh.

### 2. Real-Time Inventory Alerts

```
DT_LOW_STOCK_ALERTS
```

- **Source**: `FACT_INVENTORY` + `DIM_PRODUCT` + `DIM_STORE`
- **Logic**: Items where `QUANTITY_AVAILABLE < REORDER_POINT`
- **Target lag**: 1 minute (near real-time)
- **Demo value**: Shows operational use case

### 3. Customer RFM Segmentation

```
DT_CUSTOMER_RFM_SEGMENTS
```

- Computes Recency, Frequency, Monetary scores from `FACT_SALES`
- Assigns segments (Champions, Loyal, At Risk, Lost)
- **Target lag**: 1 hour
- **Demo value**: Marketing/analytics use case

### 4. Rolling Sales Trends (for anomaly detection)

```
DT_SALES_ROLLING_METRICS
```

- 7-day and 30-day rolling averages by store/product
- Standard deviations for anomaly flagging
- **Demo value**: Shows windowed aggregations

## Recommended Demo Approach

**Convert one view → dynamic table** to show the pattern, then add one net-new table like inventory alerts to show a different use case (operational vs. analytical).

## Data Flow Diagram

```
Raw Data Sources
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│              Dimension & Fact Tables                     │
│  DIM_DATE, DIM_CUSTOMER, DIM_PRODUCT, DIM_STORE, etc.   │
│  FACT_SALES, FACT_INVENTORY, FACT_RETURNS               │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│              Dynamic Tables (New Layer)                  │
│                                                          │
│  DT_DAILY_SALES_SUMMARY      (target_lag: 1 hour)       │
│  DT_PRODUCT_PERFORMANCE      (target_lag: 1 hour)       │
│  DT_CUSTOMER_LIFETIME_VALUE  (target_lag: 1 hour)       │
│  DT_LOW_STOCK_ALERTS         (target_lag: 1 minute)     │
│  DT_CUSTOMER_RFM_SEGMENTS    (target_lag: 1 hour)       │
│  DT_SALES_ROLLING_METRICS    (target_lag: 1 hour)       │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│              Semantic View / Cortex Agent                │
│                                                          │
│  snowskis_semantic_view.yaml                            │
│  SNOWSKIS_AGENT                                          │
└─────────────────────────────────────────────────────────┘
```

## Implementation Priority

1. **High Priority**: `DT_DAILY_SALES_SUMMARY` - Most commonly queried, shows view→DT conversion
2. **High Priority**: `DT_LOW_STOCK_ALERTS` - Shows real-time operational use case
3. **Medium Priority**: `DT_CUSTOMER_LIFETIME_VALUE` - Shows customer analytics
4. **Lower Priority**: Others as time permits

---

## Implementation: DT_DAILY_SALES_SUMMARY

### Step 1: Create the Dynamic Table

Run this SQL in Snowflake to create the dynamic table:

```sql
CREATE OR REPLACE DYNAMIC TABLE SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY
  TARGET_LAG = '1 hour'
  WAREHOUSE = COMPUTE_WH
  COMMENT = 'Daily sales summary by store - refreshes automatically from FACT_SALES'
AS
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
```

### Step 2: Grant Access to Analyst Role

```sql
GRANT SELECT ON DYNAMIC TABLE SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY 
  TO ROLE SNOWSKIS_ANALYST;
```

### Step 3: Verify the Dynamic Table

```sql
-- Check the dynamic table status
SHOW DYNAMIC TABLES LIKE 'DT_DAILY_SALES_SUMMARY' IN SCHEMA SNOWSKIS.ANALYTICS;

-- View refresh history
SELECT * 
FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
  NAME => 'SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY'
))
ORDER BY REFRESH_END_TIME DESC
LIMIT 5;

-- Query the data
SELECT * FROM SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY 
ORDER BY FULL_DATE DESC 
LIMIT 10;
```

### Step 4: Compare Performance (Optional)

```sql
-- Time the view query
SELECT * FROM SNOWSKIS.ANALYTICS.V_DAILY_SALES_SUMMARY;

-- Time the dynamic table query  
SELECT * FROM SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY;
```

### Key Differences from the View

| Aspect | V_DAILY_SALES_SUMMARY (View) | DT_DAILY_SALES_SUMMARY (Dynamic Table) |
|--------|------------------------------|----------------------------------------|
| Execution | Computes on every query | Pre-computed, reads from storage |
| Freshness | Always real-time | Up to 1 hour lag (configurable) |
| Storage | None | Stores materialized results |
| Refresh | N/A | Automatic, incremental when possible |

### Notes

- **TARGET_LAG**: Set to `'1 hour'` - adjust based on freshness requirements
  - Use `'1 minute'` for near real-time
  - Use `'DOWNSTREAM'` if other DTs depend on this one
- **WAREHOUSE**: Change `COMPUTE_WH` to your warehouse name
- The original view `V_DAILY_SALES_SUMMARY` remains unchanged - you can keep both

---

## Demo Script: Dynamic Table in Action

This script demonstrates how the dynamic table automatically refreshes when new data is added.

### Step 1: Check Current State (Before)

Run this query to see the latest data in the dynamic table:

```sql
-- Show the most recent sales dates in the dynamic table
SELECT 
    FULL_DATE,
    SUM(TRANSACTION_COUNT) AS TOTAL_TRANSACTIONS,
    SUM(NET_SALES) AS TOTAL_NET_SALES
FROM SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY
GROUP BY FULL_DATE
ORDER BY FULL_DATE DESC
LIMIT 5;
```

**Note the latest date** - new data will appear after this date.

### Step 2: Insert New Sales Data

Run this query to generate random new sales transactions for today:

```sql
-- First, ensure today's date exists in DIM_DATE (if not already there)
INSERT INTO SNOWSKIS.ANALYTICS.DIM_DATE
SELECT 
    TO_NUMBER(TO_CHAR(CURRENT_DATE(), 'YYYYMMDD')) AS DATE_KEY,
    CURRENT_DATE() AS FULL_DATE,
    DAYOFWEEK(CURRENT_DATE()) AS DAY_OF_WEEK,
    DAYNAME(CURRENT_DATE()) AS DAY_NAME,
    DAY(CURRENT_DATE()) AS DAY_OF_MONTH,
    DAYOFYEAR(CURRENT_DATE()) AS DAY_OF_YEAR,
    WEEKOFYEAR(CURRENT_DATE()) AS WEEK_OF_YEAR,
    MONTH(CURRENT_DATE()) AS MONTH_NUMBER,
    MONTHNAME(CURRENT_DATE()) AS MONTH_NAME,
    QUARTER(CURRENT_DATE()) AS QUARTER,
    YEAR(CURRENT_DATE()) AS YEAR,
    CASE WHEN MONTH(CURRENT_DATE()) >= 7 THEN YEAR(CURRENT_DATE()) + 1 ELSE YEAR(CURRENT_DATE()) END AS FISCAL_YEAR,
    CASE 
        WHEN MONTH(CURRENT_DATE()) IN (7,8,9) THEN 1
        WHEN MONTH(CURRENT_DATE()) IN (10,11,12) THEN 2
        WHEN MONTH(CURRENT_DATE()) IN (1,2,3) THEN 3
        ELSE 4 
    END AS FISCAL_QUARTER,
    DAYOFWEEK(CURRENT_DATE()) IN (0, 6) AS IS_WEEKEND,
    FALSE AS IS_HOLIDAY,
    NULL AS HOLIDAY_NAME,
    MONTH(CURRENT_DATE()) IN (12, 1, 2, 3) AS IS_PEAK_SKI_SEASON,
    MONTH(CURRENT_DATE()) IN (9, 10, 11) AS IS_PRESEASON,
    CASE 
        WHEN MONTH(CURRENT_DATE()) IN (12, 1, 2) THEN 'Winter'
        WHEN MONTH(CURRENT_DATE()) IN (3, 4, 5) THEN 'Spring'
        WHEN MONTH(CURRENT_DATE()) IN (6, 7, 8) THEN 'Summer'
        ELSE 'Fall'
    END AS SEASON_NAME
WHERE NOT EXISTS (
    SELECT 1 FROM SNOWSKIS.ANALYTICS.DIM_DATE 
    WHERE DATE_KEY = TO_NUMBER(TO_CHAR(CURRENT_DATE(), 'YYYYMMDD'))
);

-- Now insert 25 new random sales transactions for today
INSERT INTO SNOWSKIS.ANALYTICS.FACT_SALES
WITH new_sales AS (
    SELECT 
        ROW_NUMBER() OVER (ORDER BY RANDOM()) + 
            (SELECT COALESCE(MAX(SALES_KEY), 0) FROM SNOWSKIS.ANALYTICS.FACT_SALES) AS SALES_KEY,
        'TXN-DEMO-' || LPAD(ROW_NUMBER() OVER (ORDER BY RANDOM())::VARCHAR, 5, '0') AS TRANSACTION_ID,
        1 AS TRANSACTION_LINE,
        TO_NUMBER(TO_CHAR(CURRENT_DATE(), 'YYYYMMDD')) AS DATE_KEY,
        -- Random customer (1-500)
        UNIFORM(1, 500, RANDOM()) AS CUSTOMER_KEY,
        -- Random product (1-80)
        UNIFORM(1, 80, RANDOM()) AS PRODUCT_KEY,
        -- Random store (1-10)
        UNIFORM(1, 10, RANDOM()) AS STORE_KEY,
        -- Random employee (1-20)
        UNIFORM(1, 20, RANDOM()) AS EMPLOYEE_KEY,
        -- No promotion for simplicity
        NULL AS PROMOTION_KEY,
        -- Random quantity 1-3
        UNIFORM(1, 3, RANDOM()) AS QUANTITY
    FROM TABLE(GENERATOR(ROWCOUNT => 25))
)
SELECT 
    s.SALES_KEY,
    s.TRANSACTION_ID,
    s.TRANSACTION_LINE,
    s.DATE_KEY,
    s.CUSTOMER_KEY,
    s.PRODUCT_KEY,
    s.STORE_KEY,
    s.EMPLOYEE_KEY,
    s.PROMOTION_KEY,
    s.QUANTITY,
    p.UNIT_PRICE,
    p.UNIT_COST,
    0 AS DISCOUNT_AMOUNT,
    ROUND(p.UNIT_PRICE * s.QUANTITY * 0.08, 2) AS TAX_AMOUNT,
    ROUND(p.UNIT_PRICE * s.QUANTITY, 2) AS GROSS_AMOUNT,
    ROUND(p.UNIT_PRICE * s.QUANTITY * 1.08, 2) AS NET_AMOUNT,
    ROUND((p.UNIT_PRICE - p.UNIT_COST) * s.QUANTITY, 2) AS PROFIT_AMOUNT,
    CASE UNIFORM(1, 4, RANDOM()) 
        WHEN 1 THEN 'Credit'
        WHEN 2 THEN 'Debit'
        WHEN 3 THEN 'Cash'
        ELSE 'Gift Card'
    END AS PAYMENT_METHOD,
    FALSE AS IS_ONLINE_ORDER,
    'In-Store' AS ORDER_CHANNEL,
    CURRENT_TIMESTAMP() AS TRANSACTION_TIMESTAMP,
    CURRENT_TIMESTAMP() AS CREATED_AT
FROM new_sales s
JOIN SNOWSKIS.ANALYTICS.DIM_PRODUCT p ON s.PRODUCT_KEY = p.PRODUCT_KEY;
```

**Confirm the insert**: 
```sql
SELECT COUNT(*) AS new_rows 
FROM SNOWSKIS.ANALYTICS.FACT_SALES 
WHERE DATE_KEY = TO_NUMBER(TO_CHAR(CURRENT_DATE(), 'YYYYMMDD'));
```

### Step 3: Trigger a Refresh (Optional - for immediate results)

The dynamic table will refresh automatically based on TARGET_LAG. To see results immediately:

```sql
-- Force an immediate refresh
ALTER DYNAMIC TABLE SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY REFRESH;

-- Check refresh status
SELECT * 
FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
    NAME => 'SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY'
))
ORDER BY REFRESH_END_TIME DESC
LIMIT 3;
```

### Step 4: Verify New Data Appears (After)

Re-run the same query from Step 1:

```sql
-- Show the most recent sales dates in the dynamic table
SELECT 
    FULL_DATE,
    SUM(TRANSACTION_COUNT) AS TOTAL_TRANSACTIONS,
    SUM(NET_SALES) AS TOTAL_NET_SALES
FROM SNOWSKIS.ANALYTICS.DT_DAILY_SALES_SUMMARY
GROUP BY FULL_DATE
ORDER BY FULL_DATE DESC
LIMIT 5;
```

**You should now see today's date** with the 25 new transactions reflected in the dynamic table.

### Demo Talking Points

1. **Before**: Dynamic table shows data through the last loaded date
2. **Insert**: New sales data added to FACT_SALES (source table)
3. **Refresh**: Dynamic table automatically detects changes and refreshes
4. **After**: New data appears without manually rebuilding anything

This demonstrates the "set it and forget it" nature of dynamic tables - they keep themselves up to date automatically.
