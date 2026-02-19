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
