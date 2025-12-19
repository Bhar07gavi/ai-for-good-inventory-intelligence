-- =========================================================
CREATE OR REPLACE TABLE STOCK_ALERTS (
    alert_date DATE,
    location STRING,
    item STRING,
    priority STRING,
    message STRING
);

DROP TASK IF EXISTS DAILY_ALERT_TASK;

CREATE TASK DAILY_ALERT_TASK
WAREHOUSE = DEMO_WH
SCHEDULE = 'USING CRON 0 6 * * * UTC'
AS
INSERT INTO STOCK_ALERTS
SELECT
    CURRENT_DATE,
    location,
    item,
    risk_band,
    CASE
        WHEN risk_band = 'VERY_HIGH' THEN 'Immediate action required'
        WHEN risk_band = 'HIGH' THEN 'Reorder urgently'
        ELSE 'Monitor stock'
    END
FROM STOCK_HEALTH
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY location, item
    ORDER BY stock_date DESC
) = 1
AND risk_band IN ('VERY_HIGH','HIGH');

ALTER TASK DAILY_ALERT_TASK RESUME;
EXECUTE TASK DAILY_ALERT_TASK;