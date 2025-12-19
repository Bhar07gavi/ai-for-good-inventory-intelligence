CREATE OR REPLACE VIEW INVENTORY_ANALYTICS AS
SELECT
    h.stock_date,
    h.location,
    h.item,
    h.category,
    h.stock_status,
    h.risk_band,
    r.reorder_qty,
    s.risk_score,
    d.avg_daily_demand
FROM STOCK_HEALTH h
LEFT JOIN REORDER_RECOMMENDATIONS r
    ON h.location = r.location AND h.item = r.item
LEFT JOIN STOCK_RISK_SCORE s
    ON h.location = s.location AND h.item = s.item
LEFT JOIN DEMAND_TREND d
    ON h.location = d.location AND h.item = d.item;