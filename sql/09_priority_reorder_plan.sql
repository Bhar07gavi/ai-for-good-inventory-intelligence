CREATE OR REPLACE VIEW PRIORITY_REORDER_PLAN AS
SELECT
    location,
    item,
    reorder_qty,
    risk_band,
    CASE
        WHEN risk_band = 'VERY_HIGH' THEN 1
        WHEN risk_band = 'HIGH' THEN 2
        ELSE 3
    END AS procurement_priority
FROM REORDER_RECOMMENDATIONS;