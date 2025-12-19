
INSERT INTO DAILY_STOCK
WITH locations AS (
    SELECT column1 AS location FROM VALUES
    ('Pune'), ('Mumbai'), ('Nashik'), ('Nagpur'), ('Aurangabad'),
    ('Solapur'), ('Kolhapur'), ('Satara'), ('Jalgaon'), ('Amravati')
),
items AS (
    SELECT * FROM VALUES
    ('Paracetamol','Medicine','tablets',5,'Govt Supplier'),
    ('Insulin','Medicine','vials',10,'Cold Chain Supplier'),
    ('ORS','Medicine','packets',4,'Govt Supplier'),
    ('Amoxicillin','Medicine','capsules',6,'Govt Supplier'),
    ('Rice','Food','kg',7,'FCI'),
    ('Wheat','Food','kg',6,'FCI'),
    ('Dal','Food','kg',8,'FCI'),
    ('Cooking Oil','Food','liters',9,'Private Supplier'),
    ('Milk Powder','Food','kg',5,'Private Supplier'),
    ('Sugar','Food','kg',7,'FCI')
),
dates AS (
    SELECT DATEADD(day, seq4(), '2025-08-01') AS stock_date
    FROM TABLE(GENERATOR(ROWCOUNT => 30))
)
SELECT
    d.stock_date,
    l.location,
    i.column1 AS item,
    i.column2 AS category,

    /* Opening stock */
    500 + UNIFORM(0, 500, RANDOM()) AS opening_stock,

    /* Received */
    CASE 
        WHEN UNIFORM(0,10,RANDOM()) > 7 
        THEN UNIFORM(50,300,RANDOM()) 
        ELSE 0 
    END AS received,

    /* Issued (daily consumption) */
    UNIFORM(20,150,RANDOM()) AS issued,

    /* Closing stock */
    GREATEST(
        (500 + UNIFORM(0,500,RANDOM())) 
        + (CASE WHEN UNIFORM(0,10,RANDOM()) > 7 THEN UNIFORM(50,300,RANDOM()) ELSE 0 END)
        - UNIFORM(20,150,RANDOM()),
        0
    ) AS closing_stock,

    i.column3 AS unit,

    /* Expiry risk */
    CASE 
        WHEN UNIFORM(0,10,RANDOM()) > 8 THEN TRUE 
        ELSE FALSE 
    END AS expiry_risk,

    i.column4 AS lead_time_days,
    i.column5 AS supplier
FROM dates d
CROSS JOIN locations l
CROSS JOIN items i;


ALTER DYNAMIC TABLE STOCK_HEALTH REFRESH;

SELECT COUNT(*) FROM DAILY_STOCK;

