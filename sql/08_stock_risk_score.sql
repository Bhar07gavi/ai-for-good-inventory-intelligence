CREATE OR REPLACE VIEW STOCK_RISK_SCORE AS
SELECT
    location,
    item,
    days_of_stock,
    lead_time_days,
    (lead_time_days * 10) +
    (CASE WHEN days_of_stock < 3 THEN 50 ELSE 10 END) AS risk_score,
    risk_band
FROM STOCK_HEALTH;
