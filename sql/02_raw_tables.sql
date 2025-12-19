CREATE OR REPLACE TABLE DAILY_STOCK (
    stock_date DATE,
    location STRING,
    item STRING,
    category STRING,
    opening_stock INT,
    received INT,
    issued INT,
    closing_stock INT,
    unit STRING,
    expiry_risk BOOLEAN,
    lead_time_days INT,
    supplier STRING
);