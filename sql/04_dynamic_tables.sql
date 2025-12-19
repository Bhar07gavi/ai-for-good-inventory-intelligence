CREATE OR REPLACE DYNAMIC TABLE STOCK_HEALTH
TARGET_LAG = '1 DAY'
WAREHOUSE = DEMO_WH
AS
SELECT
    stock_date,
    location,
    item,
    category,
    supplier,
    unit,
    expiry_risk,
    closing_stock,
    issued AS daily_consumption,
    lead_time_days,
    ROUND(closing_stock / NULLIF(issued,1),2) AS days_of_stock,

    CASE
        WHEN closing_stock / NULLIF(issued,1) < lead_time_days THEN 'CRITICAL'
        WHEN closing_stock / NULLIF(issued,1) < lead_time_days + 3 THEN 'LOW'
        WHEN closing_stock / NULLIF(issued,1) <= lead_time_days * 2 THEN 'OK'
        ELSE 'OVERSTOCK'
    END AS stock_status,

    CASE
        WHEN expiry_risk THEN 'VERY_HIGH'
        WHEN closing_stock / NULLIF(issued,1) < lead_time_days THEN 'HIGH'
        WHEN closing_stock / NULLIF(issued,1) < lead_time_days + 3 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS risk_band
FROM DAILY_STOCK;

ALTER DYNAMIC TABLE STOCK_HEALTH REFRESH;