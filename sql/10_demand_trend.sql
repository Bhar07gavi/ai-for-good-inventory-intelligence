CREATE OR REPLACE VIEW DEMAND_TREND AS
SELECT
    location,
    item,
    category,
    AVG(daily_consumption) AS avg_daily_demand,
    MAX(daily_consumption) AS peak_demand
FROM STOCK_HEALTH
GROUP BY location, item, category;