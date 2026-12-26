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
