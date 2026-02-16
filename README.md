# Snowskis and Company - Analytics Demo

A complete analytics data warehouse demo for **Snowskis and Company**, a fictional ski and snowboard retailer. This repository provides the SQL setup scripts to create a star schema data model optimized for retail analytics in Snowflake.

## Overview

This demo creates an analytics-ready data warehouse with:
- **7 Dimension Tables** - Reference data for dates, customers, products, stores, employees, promotions, and suppliers
- **3 Fact Tables** - Transactional data for sales, inventory, and returns
- **3 Analytics Views** - Pre-built views for common reporting needs

## Prerequisites

- Snowflake account with appropriate permissions
- Role with `CREATE DATABASE` privilege (or have an admin run the setup)
- SQL client (Snowsight, SnowSQL, or any Snowflake-compatible tool)

## Quick Start

1. Clone this repository:
   ```bash
   git clone <repository-url>
   cd coco_skis
   ```

2. Connect to your Snowflake account

3. Run the setup script:
   ```sql
   -- In Snowflake, execute the contents of setup.sql
   -- This creates the SNOWSKIS database with all tables
   ```

4. Populate the tables with your demo data

5. Run analytics queries against the views or tables

## Schema Diagram

```
                                    ┌─────────────────┐
                                    │    DIM_DATE     │
                                    │─────────────────│
                                    │ DATE_KEY (PK)   │
                                    │ FULL_DATE       │
                                    │ IS_PEAK_SEASON  │
                                    └────────┬────────┘
                                             │
┌─────────────────┐   ┌─────────────────┐    │    ┌─────────────────┐
│  DIM_CUSTOMER   │   │  DIM_PRODUCT    │    │    │   DIM_STORE     │
│─────────────────│   │─────────────────│    │    │─────────────────│
│ CUSTOMER_KEY(PK)│   │ PRODUCT_KEY(PK) │    │    │ STORE_KEY (PK)  │
│ LOYALTY_TIER    │   │ CATEGORY        │    │    │ STORE_TYPE      │
│ PREFERRED_SPORT │   │ BRAND           │    │    │ NEAREST_RESORT  │
└────────┬────────┘   └────────┬────────┘    │    └────────┬────────┘
         │                     │             │             │
         │    ┌────────────────┴─────────────┴─────────────┤
         │    │                                            │
         └────┼──────────────┐                             │
              │              │                             │
              ▼              ▼                             ▼
        ┌─────────────────────────────────────────────────────────┐
        │                      FACT_SALES                          │
        │─────────────────────────────────────────────────────────│
        │ SALES_KEY (PK)  │ TRANSACTION_ID    │ QUANTITY          │
        │ DATE_KEY (FK)   │ CUSTOMER_KEY (FK) │ UNIT_PRICE        │
        │ PRODUCT_KEY(FK) │ STORE_KEY (FK)    │ NET_AMOUNT        │
        │ EMPLOYEE_KEY(FK)│ PROMOTION_KEY(FK) │ PROFIT_AMOUNT     │
        └─────────────────────────────────────────────────────────┘
              │              │                             │
              │              │                             │
         ┌────┴────┐    ┌────┴────┐                  ┌─────┴─────┐
         ▼         ▼    ▼         ▼                  ▼           ▼
┌─────────────────┐   ┌─────────────────┐    ┌─────────────────────┐
│  DIM_EMPLOYEE   │   │  DIM_PROMOTION  │    │    DIM_SUPPLIER     │
│─────────────────│   │─────────────────│    │─────────────────────│
│ EMPLOYEE_KEY(PK)│   │ PROMOTION_KEY   │    │ SUPPLIER_KEY (PK)   │
│ JOB_TITLE       │   │ DISCOUNT_TYPE   │    │ BRAND_NAME          │
│ COMMISSION_RATE │   │ START/END_DATE  │    │ PRODUCT_CATEGORIES  │
└─────────────────┘   └─────────────────┘    └─────────────────────┘


Additional Fact Tables:

┌─────────────────────────────────────────────────────────────┐
│                     FACT_INVENTORY                           │
│─────────────────────────────────────────────────────────────│
│ DATE_KEY (FK)   │ PRODUCT_KEY (FK) │ STORE_KEY (FK)         │
│ QUANTITY_ON_HAND│ QUANTITY_AVAILABLE│ INVENTORY_VALUE       │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                      FACT_RETURNS                            │
│─────────────────────────────────────────────────────────────│
│ DATE_KEY (FK)   │ PRODUCT_KEY (FK) │ CUSTOMER_KEY (FK)      │
│ RETURN_REASON   │ REFUND_AMOUNT    │ DAYS_SINCE_PURCHASE    │
└─────────────────────────────────────────────────────────────┘
```

## Table Reference

### Dimension Tables

| Table | Description | Key Attributes |
|-------|-------------|----------------|
| `DIM_DATE` | Calendar dimension with ski-season attributes | Peak season flags, holiday indicators, fiscal periods |
| `DIM_CUSTOMER` | Customer demographics and loyalty | Loyalty tier, preferred sport, skill level, acquisition channel |
| `DIM_PRODUCT` | Product catalog | Category (Skis/Snowboards/etc.), brand, skill level target, pricing |
| `DIM_STORE` | Retail locations | Store type, region, nearest ski resort, amenities |
| `DIM_EMPLOYEE` | Sales staff | Job title, commission rate, certifications |
| `DIM_PROMOTION` | Marketing campaigns | Discount type/value, target audience, date range |
| `DIM_SUPPLIER` | Brands and suppliers | Brand name, product categories, lead times |

### Fact Tables

| Table | Grain | Key Measures |
|-------|-------|--------------|
| `FACT_SALES` | One row per transaction line item | Quantity, gross/net amount, profit, discount |
| `FACT_INVENTORY` | One row per product/store/date | Quantity on hand, available, inventory value |
| `FACT_RETURNS` | One row per return line item | Refund amount, return reason, days since purchase |

### Pre-Built Views

| View | Purpose |
|------|---------|
| `V_DAILY_SALES_SUMMARY` | Daily sales aggregated by store and date |
| `V_PRODUCT_PERFORMANCE` | Product-level sales metrics |
| `V_CUSTOMER_LIFETIME_VALUE` | Customer LTV and purchase history |

## Product Categories

The `DIM_PRODUCT` table supports these product categories:

| Category | Example Subcategories |
|----------|----------------------|
| **Skis** | All-Mountain, Powder, Park, Racing, Touring |
| **Snowboards** | All-Mountain, Freestyle, Freeride, Splitboard |
| **Boots** | Ski Boots, Snowboard Boots |
| **Bindings** | Ski Bindings, Snowboard Bindings |
| **Apparel** | Jackets, Pants, Base Layers, Gloves, Goggles |
| **Accessories** | Helmets, Bags, Tuning Equipment, Poles |

## Sample Analytics Queries

After populating the tables, try these analytics queries:

### Sales by Season
```sql
-- Compare peak ski season vs. off-season sales
SELECT 
    d.YEAR,
    CASE WHEN d.IS_PEAK_SKI_SEASON THEN 'Peak Season' ELSE 'Off Season' END AS season,
    SUM(f.NET_AMOUNT) AS total_sales,
    COUNT(DISTINCT f.TRANSACTION_ID) AS transactions
FROM SNOWSKIS.ANALYTICS.FACT_SALES f
JOIN SNOWSKIS.ANALYTICS.DIM_DATE d ON f.DATE_KEY = d.DATE_KEY
GROUP BY d.YEAR, d.IS_PEAK_SKI_SEASON
ORDER BY d.YEAR, season;
```

### Top Products by Category
```sql
-- Best sellers in each product category
SELECT 
    p.CATEGORY,
    p.PRODUCT_NAME,
    p.BRAND,
    SUM(f.QUANTITY) AS units_sold,
    SUM(f.NET_AMOUNT) AS revenue
FROM SNOWSKIS.ANALYTICS.FACT_SALES f
JOIN SNOWSKIS.ANALYTICS.DIM_PRODUCT p ON f.PRODUCT_KEY = p.PRODUCT_KEY
GROUP BY p.CATEGORY, p.PRODUCT_NAME, p.BRAND
QUALIFY ROW_NUMBER() OVER (PARTITION BY p.CATEGORY ORDER BY SUM(f.NET_AMOUNT) DESC) <= 5
ORDER BY p.CATEGORY, revenue DESC;
```

### Customer Segmentation by Loyalty Tier
```sql
-- Revenue and transaction patterns by loyalty tier
SELECT 
    c.LOYALTY_TIER,
    COUNT(DISTINCT c.CUSTOMER_KEY) AS customer_count,
    SUM(f.NET_AMOUNT) AS total_revenue,
    AVG(f.NET_AMOUNT) AS avg_transaction_value,
    SUM(f.NET_AMOUNT) / COUNT(DISTINCT c.CUSTOMER_KEY) AS revenue_per_customer
FROM SNOWSKIS.ANALYTICS.FACT_SALES f
JOIN SNOWSKIS.ANALYTICS.DIM_CUSTOMER c ON f.CUSTOMER_KEY = c.CUSTOMER_KEY
GROUP BY c.LOYALTY_TIER
ORDER BY total_revenue DESC;
```

### Store Performance Near Resorts
```sql
-- How does proximity to ski resorts affect sales?
SELECT 
    s.STORE_NAME,
    s.NEAREST_RESORT,
    s.DISTANCE_TO_RESORT_MI,
    SUM(f.NET_AMOUNT) AS total_sales,
    SUM(f.PROFIT_AMOUNT) AS total_profit
FROM SNOWSKIS.ANALYTICS.FACT_SALES f
JOIN SNOWSKIS.ANALYTICS.DIM_STORE s ON f.STORE_KEY = s.STORE_KEY
GROUP BY s.STORE_NAME, s.NEAREST_RESORT, s.DISTANCE_TO_RESORT_MI
ORDER BY s.DISTANCE_TO_RESORT_MI;
```

### Return Rate Analysis
```sql
-- Return rates by product category and reason
SELECT 
    p.CATEGORY,
    r.RETURN_REASON,
    COUNT(*) AS return_count,
    SUM(r.NET_REFUND_AMOUNT) AS total_refunds,
    AVG(r.DAYS_SINCE_PURCHASE) AS avg_days_to_return
FROM SNOWSKIS.ANALYTICS.FACT_RETURNS r
JOIN SNOWSKIS.ANALYTICS.DIM_PRODUCT p ON r.PRODUCT_KEY = p.PRODUCT_KEY
GROUP BY p.CATEGORY, r.RETURN_REASON
ORDER BY p.CATEGORY, return_count DESC;
```

## Files in This Repository

| File | Description |
|------|-------------|
| `setup.sql` | Complete DDL to create database, schema, and all tables |
| `README.md` | This documentation file |

## Next Steps

After running `setup.sql`, you'll need to:

1. **Populate DIM_DATE** - Generate date records (typically 3-5 years of dates)
2. **Load dimension data** - Add customers, products, stores, employees, etc.
3. **Load fact data** - Insert sales transactions, inventory snapshots, returns
4. **Validate the model** - Run the sample queries to verify data integrity

## License

This demo is provided for educational and demonstration purposes.

---

*Generated with Cortex Code - February 2026*
