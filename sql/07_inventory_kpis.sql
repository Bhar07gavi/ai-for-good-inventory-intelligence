CREATE OR REPLACE VIEW INVENTORY_KPIS AS
SELECT
    COUNT(DISTINCT location) AS total_locations,
    COUNT(DISTINCT item) AS total_items,
    SUM(CASE WHEN stock_status = 'CRITICAL' THEN 1 ELSE 0 END) AS critical_items
FROM (
    SELECT
        location,
        item,
        stock_status,
        ROW_NUMBER() OVER (
            PARTITION BY location, item
            ORDER BY stock_date DESC
        ) rn
    FROM STOCK_HEALTH
)
WHERE rn = 1;
