CREATE OR REPLACE TABLE REORDER_RECOMMENDATIONS AS
SELECT
    location,
    item,
    category,
    supplier,
    unit,
    closing_stock,
    daily_consumption,
    lead_time_days,
    GREATEST(
        (daily_consumption * (lead_time_days + 3)) - closing_stock,
        0
    ) AS reorder_qty,
    stock_status,
    risk_band
FROM STOCK_HEALTH
WHERE stock_status IN ('CRITICAL','LOW');