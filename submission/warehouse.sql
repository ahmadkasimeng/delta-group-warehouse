-- =====================================================================
-- Delta Group warehouse (schema delta_dw)
-- Order: dim_date, dim_product, dim_customer (facts come after them,
-- because the facts have foreign keys that point to the dimensions).
-- =====================================================================

DROP SCHEMA IF EXISTS delta_dw CASCADE;
CREATE SCHEMA delta_dw;


-- ---------------------------------------------------------------------
--ِِ 1) dim_date: According to the requirements: 
-- One row per calendar day, 730 days from 2025-01-01.
-- Fiscal year starts on 1 October and is named by the year it ends
-- Weekend = Friday and Saturday.
-- date_key is the date as a number YYYYMMDD, as the brief asks.
-- ---------------------------------------------------------------------
CREATE TABLE delta_dw.dim_date (
    date_key     INT     PRIMARY KEY,
    full_date    DATE    NOT NULL UNIQUE,
    year         INT     NOT NULL,
    quarter      INT     NOT NULL,
    month        INT     NOT NULL,
    month_name   TEXT    NOT NULL,
    year_month   TEXT    NOT NULL,
    day_name     TEXT    NOT NULL,
    is_weekend   BOOLEAN NOT NULL,
    fiscal_year  INT     NOT NULL,
    fiscal_month INT     NOT NULL
);

-- The days are made with an integer series (0 to 729 added to 2025-01-01),
-- not a date/interval series: on a server in the Africa/Cairo time zone the
-- daylight-saving switch at midnight made the date series lose one day (729 rows).
INSERT INTO delta_dw.dim_date (
    date_key, full_date, year, quarter, month, month_name,
    year_month, day_name, is_weekend, fiscal_year, fiscal_month
)
WITH calendar_days AS (
    SELECT DATE '2025-01-01' + n AS full_date
    FROM generate_series(0, 729) AS n
)
SELECT
    CAST(TO_CHAR(full_date, 'YYYYMMDD') AS INT) AS date_key,
    full_date,
    EXTRACT(YEAR    FROM full_date) AS year,
    EXTRACT(QUARTER FROM full_date) AS quarter,
    EXTRACT(MONTH   FROM full_date) AS month,
    TO_CHAR(full_date, 'FMMonth')   AS month_name,
    TO_CHAR(full_date, 'YYYY-MM')   AS year_month,
    TO_CHAR(full_date, 'FMDay')     AS day_name,
    -- ISODOW: Monday = 1 ... Friday = 5, Saturday = 6, Sunday = 7
    EXTRACT(ISODOW FROM full_date) IN (5, 6) AS is_weekend,
    -- October to December belong to the next fiscal year
    CASE
        WHEN EXTRACT(MONTH FROM full_date) >= 10 THEN EXTRACT(YEAR FROM full_date) + 1
        ELSE EXTRACT(YEAR FROM full_date)
    END AS fiscal_year,
    -- October = fiscal month 1 ... September = fiscal month 12
    CASE
        WHEN EXTRACT(MONTH FROM full_date) >= 10 THEN EXTRACT(MONTH FROM full_date) - 9
        ELSE EXTRACT(MONTH FROM full_date) + 3
    END AS fiscal_month
FROM calendar_days;


-- ---------------------------------------------------------------------
-- 2) dim_product: one row per product, with a surrogate key.
-- product_key comes from ROW_NUMBER ordered by product_code, so every run gives each product the same key
-- product_code is the business key: UNIQUE, so a product can never appear twice
-- ---------------------------------------------------------------------
CREATE TABLE delta_dw.dim_product (
    product_key  INT           PRIMARY KEY,
    product_code TEXT          NOT NULL UNIQUE,
    product_name TEXT          NOT NULL,
    category     TEXT          NOT NULL,
    list_price   NUMERIC(10,2) NOT NULL
);

INSERT INTO delta_dw.dim_product (
    product_key, product_code, product_name, category, list_price
)
SELECT
    ROW_NUMBER() OVER (ORDER BY product_code) AS product_key,
    product_code,
    product_name,
    category,
    list_price
FROM delta_raw.products;


-- ---------------------------------------------------------------------
-- 3) dim_customer: Type 2 (keeps the history of each customer).
-- Source: delta_raw.crm_log (38 rows, not clean).
-- Rule: only a change of city, region or channel starts a new version.
-- A row that only changes the phone, and a duplicate row, are noise.
-- ---------------------------------------------------------------------
CREATE TABLE delta_dw.dim_customer (
    customer_key  INT     PRIMARY KEY,
    customer_id   TEXT    NOT NULL,
    customer_name TEXT    NOT NULL,
    city          TEXT    NOT NULL,
    region        TEXT    NOT NULL,
    channel       TEXT    NOT NULL,
    valid_from    DATE    NOT NULL,
    valid_to      DATE    NOT NULL,
    is_current    BOOLEAN NOT NULL,
    UNIQUE (customer_id, valid_from)
);

INSERT INTO delta_dw.dim_customer (
    customer_key, customer_id, customer_name, city, region, channel,
    valid_from, valid_to, is_current
)
-- Step 1: Dropping phone and removing exact duplicates.
WITH crm_rows_without_duplicates AS (
    SELECT DISTINCT
        customer_id,
        customer_name,
        city,
        region,
        channel,
        effective_date
    FROM delta_raw.crm_log
),
-- Step 2: Putting the previous row's city, region and channel next to each row
-- (previous = the same customer's row just before it in date order).
crm_rows_with_previous_values AS (
    SELECT
        customer_id,
        customer_name,
        city,
        region,
        channel,
        effective_date,
        LAG(city)    OVER (PARTITION BY customer_id ORDER BY effective_date) AS prev_city,
        LAG(region)  OVER (PARTITION BY customer_id ORDER BY effective_date) AS prev_region,
        LAG(channel) OVER (PARTITION BY customer_id ORDER BY effective_date) AS prev_channel
    FROM crm_rows_without_duplicates
),
-- Step 3: keeping only the rows that start a version: the customer's first row,
-- or a row whose city, region or channel differs from the row before it.
-- Phone-only changes are dropped here .
rows_that_start_a_version AS (
    SELECT
        customer_id,
        customer_name,
        city,
        region,
        channel,
        effective_date AS valid_from
    FROM crm_rows_with_previous_values
    WHERE prev_city IS NULL
       OR city    IS DISTINCT FROM prev_city
       OR region  IS DISTINCT FROM prev_region
       OR channel IS DISTINCT FROM prev_channel
),
-- Step 4: finding when each version ends: the day before the next version starts.
versions_with_next_start_date AS (
    SELECT
        customer_id,
        customer_name,
        city,
        region,
        channel,
        valid_from,
        LEAD(valid_from) OVER (PARTITION BY customer_id ORDER BY valid_from) AS next_valid_from
    FROM rows_that_start_a_version
)
-- Step 5: building the final rows. The last version stays open (9999-12-31, is_current = true).
SELECT
    ROW_NUMBER() OVER (ORDER BY customer_id, valid_from) AS customer_key,
    customer_id,
    customer_name,
    city,
    region,
    channel,
    valid_from,
    COALESCE(next_valid_from - 1, DATE '9999-12-31') AS valid_to,
    next_valid_from IS NULL AS is_current
FROM versions_with_next_start_date;




-- Run after warehouse.sql (once fact_sales, fact_returns, and kpi_slice are added):
-- SELECT * FROM delta_raw.check_project();




-- =====================================================================
-- Core facts and KPI view (Role 3). Source: wip/sql/02_facts_and_kpi.sql
-- =====================================================================
-- Role 3: Core facts, required foreign keys, and the January 2026 KPI slice.
-- Run after the three dimensions in submission/warehouse.sql.

CREATE TABLE delta_dw.fact_sales (
    sales_order_id TEXT NOT NULL,
    line_no INTEGER NOT NULL,
    order_date_key INTEGER NOT NULL,
    ship_date_key INTEGER NOT NULL,
    customer_key INTEGER NOT NULL,
    product_key INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    net_amount NUMERIC(10,2) NOT NULL,
    cost_amount NUMERIC(10,2) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    discount_pct INTEGER NOT NULL,
    CONSTRAINT pk_fact_sales PRIMARY KEY (sales_order_id, line_no),
    CONSTRAINT fk_fact_sales_order_date FOREIGN KEY (order_date_key) REFERENCES delta_dw.dim_date(date_key),
    CONSTRAINT fk_fact_sales_ship_date FOREIGN KEY (ship_date_key) REFERENCES delta_dw.dim_date(date_key),
    CONSTRAINT fk_fact_sales_customer FOREIGN KEY (customer_key) REFERENCES delta_dw.dim_customer(customer_key),
    CONSTRAINT fk_fact_sales_product FOREIGN KEY (product_key) REFERENCES delta_dw.dim_product(product_key)
);

INSERT INTO delta_dw.fact_sales (
    sales_order_id, line_no, order_date_key, ship_date_key, customer_key,
    product_key, quantity, net_amount, cost_amount, unit_price, discount_pct
)
SELECT s.sales_order_id, s.line_no,
       TO_CHAR(s.order_date, 'YYYYMMDD')::INTEGER,
       TO_CHAR(s.ship_date, 'YYYYMMDD')::INTEGER,
       c.customer_key, p.product_key, s.quantity, s.net_amount, s.cost_amount,
       s.unit_price, s.discount_pct
FROM delta_raw.sales_lines AS s
JOIN delta_dw.dim_customer AS c
  ON c.customer_id = s.customer_id
 AND s.order_date BETWEEN c.valid_from AND c.valid_to
JOIN delta_dw.dim_product AS p ON p.product_code = s.product_code;

CREATE TABLE delta_dw.fact_returns (
    return_id TEXT PRIMARY KEY,
    sales_order_id TEXT NOT NULL,
    line_no INTEGER NOT NULL,
    return_date_key INTEGER NOT NULL,
    customer_key INTEGER NOT NULL,
    product_key INTEGER NOT NULL,
    return_qty INTEGER NOT NULL,
    refund_amount NUMERIC(10,2) NOT NULL,
    reason TEXT NOT NULL,
    CONSTRAINT uq_fact_returns_sales_line UNIQUE (sales_order_id, line_no),
    CONSTRAINT fk_fact_returns_return_date FOREIGN KEY (return_date_key) REFERENCES delta_dw.dim_date(date_key),
    CONSTRAINT fk_fact_returns_customer FOREIGN KEY (customer_key) REFERENCES delta_dw.dim_customer(customer_key),
    CONSTRAINT fk_fact_returns_product FOREIGN KEY (product_key) REFERENCES delta_dw.dim_product(product_key),
    CONSTRAINT fk_fact_returns_sales_line FOREIGN KEY (sales_order_id, line_no)
        REFERENCES delta_dw.fact_sales(sales_order_id, line_no)
);

INSERT INTO delta_dw.fact_returns (
    return_id, sales_order_id, line_no, return_date_key, customer_key,
    product_key, return_qty, refund_amount, reason
)
SELECT r.return_id, r.sales_order_id, r.line_no,
       TO_CHAR(r.return_date, 'YYYYMMDD')::INTEGER,
       s.customer_key, s.product_key, r.return_qty, r.refund_amount, r.reason
FROM delta_raw.returns AS r
JOIN delta_dw.fact_sales AS s
  ON s.sales_order_id = r.sales_order_id AND s.line_no = r.line_no;

CREATE VIEW delta_dw.kpi_slice (kpi, value) AS
WITH sales_by_order_date AS (
    SELECT fs.sales_order_id, fs.line_no, fs.net_amount, fs.cost_amount,
           d.full_date, d.year_month, d.fiscal_year, d.fiscal_month, c.region
    FROM delta_dw.fact_sales fs
    JOIN delta_dw.dim_date d ON d.date_key = fs.order_date_key
    JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
), jan_delta AS (
    SELECT * FROM sales_by_order_date
    WHERE year_month = '2026-01' AND region = 'Delta'
), jan_refunds AS (
    SELECT SUM(fr.refund_amount) AS refunds
    FROM delta_dw.fact_returns fr
    JOIN delta_dw.dim_date rd ON rd.date_key = fr.return_date_key
    JOIN delta_dw.fact_sales fs
      ON fs.sales_order_id = fr.sales_order_id AND fs.line_no = fr.line_no
    JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
    WHERE rd.year_month = '2026-01' AND c.region = 'Delta'
), kpi_values AS (
    SELECT 'Net Sales'::TEXT AS kpi, SUM(net_amount)::NUMERIC AS raw_value FROM jan_delta
    UNION ALL
    SELECT 'Orders', COUNT(DISTINCT sales_order_id)::NUMERIC FROM jan_delta
    UNION ALL
    SELECT 'Average Order Value', SUM(net_amount) / NULLIF(COUNT(DISTINCT sales_order_id), 0) FROM jan_delta
    UNION ALL
    SELECT 'Net Sales LY', SUM(net_amount)::NUMERIC FROM sales_by_order_date
      WHERE year_month = '2025-01' AND region = 'Delta'
    UNION ALL
    SELECT 'Gross Margin %', (SUM(net_amount) - SUM(cost_amount)) * 100 / NULLIF(SUM(net_amount), 0) FROM jan_delta
    UNION ALL
    SELECT 'Refunds', refunds FROM jan_refunds
    UNION ALL
    SELECT 'Return Rate %', refunds * 100 / NULLIF((SELECT SUM(net_amount) FROM jan_delta), 0) FROM jan_refunds
    UNION ALL
    SELECT 'Net Sales FYTD', SUM(net_amount)::NUMERIC FROM sales_by_order_date
      WHERE fiscal_year = 2026 AND fiscal_month <= 4 AND region = 'Delta'
)
SELECT kpi, ROUND(COALESCE(raw_value, 0)::NUMERIC, 2)::NUMERIC(12,2) AS value
FROM kpi_values;

