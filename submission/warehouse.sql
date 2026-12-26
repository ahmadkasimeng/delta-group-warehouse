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


