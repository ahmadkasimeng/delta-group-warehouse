-- Role 4: Tier 3 late-arriving CRM change and integrity views.
-- Run after tier2.sql. Re-running leaves the dimension/facts unchanged.

DROP TABLE IF EXISTS tier3_pending_customer;
CREATE TEMP TABLE tier3_pending_customer ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT ON (l.customer_id, l.effective_date)
       l.customer_id, l.customer_name, l.city, l.region, l.channel, l.effective_date,
       c.customer_key AS old_customer_key, c.valid_from AS old_valid_from,
       c.valid_to AS old_valid_to, c.is_current AS old_is_current
FROM delta_raw.crm_late AS l
JOIN delta_dw.dim_customer AS c
  ON c.customer_id = l.customer_id
 AND l.effective_date BETWEEN c.valid_from AND c.valid_to
WHERE NOT EXISTS (
    SELECT 1 FROM delta_dw.dim_customer already
    WHERE already.customer_id = l.customer_id AND already.valid_from = l.effective_date
      AND already.city = l.city AND already.region = l.region AND already.channel = l.channel
)
ORDER BY l.customer_id, l.effective_date, c.valid_from;

-- Shorten the historical version containing the late effective date.
UPDATE delta_dw.dim_customer AS c
SET valid_to = p.effective_date - 1,
    is_current = FALSE
FROM tier3_pending_customer AS p
WHERE c.customer_key = p.old_customer_key
  AND p.effective_date > p.old_valid_from;

INSERT INTO delta_dw.dim_customer (
    customer_key, customer_id, customer_name, city, region, channel,
    valid_from, valid_to, is_current, current_region
)
SELECT (SELECT COALESCE(MAX(customer_key), 0) FROM delta_dw.dim_customer)
         + ROW_NUMBER() OVER (ORDER BY p.customer_id, p.effective_date),
       p.customer_id, p.customer_name, p.city, p.region, p.channel,
       p.effective_date, p.old_valid_to, p.old_is_current, p.region
FROM tier3_pending_customer p
WHERE NOT EXISTS (
    SELECT 1 FROM delta_dw.dim_customer already
    WHERE already.customer_id = p.customer_id AND already.valid_from = p.effective_date
      AND already.city = p.city AND already.region = p.region AND already.channel = p.channel
);

-- Keep current_region synchronized on every version of every customer
-- (e.g., K-310's split new version is now is_current = TRUE with region = 'Coast').
UPDATE delta_dw.dim_customer AS historical
SET current_region = current_version.region
FROM delta_dw.dim_customer AS current_version
WHERE current_version.customer_id = historical.customer_id
  AND current_version.is_current
  AND historical.current_region IS DISTINCT FROM current_version.region;

-- Re-key sales by their order-date version, then keep returns aligned to sales.
UPDATE delta_dw.fact_sales AS fs
SET customer_key = c.customer_key
FROM delta_raw.sales_lines AS raw
JOIN delta_dw.dim_customer AS c
  ON c.customer_id = raw.customer_id
 AND raw.order_date BETWEEN c.valid_from AND c.valid_to
WHERE fs.sales_order_id = raw.sales_order_id
  AND fs.line_no = raw.line_no
  AND fs.customer_key IS DISTINCT FROM c.customer_key;

UPDATE delta_dw.fact_returns AS fr
SET customer_key = fs.customer_key,
    product_key = fs.product_key
FROM delta_dw.fact_sales AS fs
WHERE fs.sales_order_id = fr.sales_order_id
  AND fs.line_no = fr.line_no
  AND (fr.customer_key, fr.product_key) IS DISTINCT FROM (fs.customer_key, fs.product_key);

-- Flag gaps, overlaps, or inverted ranges in dim_customer.
CREATE OR REPLACE VIEW delta_dw.dim_customer_problems AS
WITH ordered_versions AS (
    SELECT customer_key, customer_id, valid_from, valid_to,
           LAG(valid_to) OVER (PARTITION BY customer_id ORDER BY valid_from, customer_key) AS previous_valid_to
    FROM delta_dw.dim_customer
)
SELECT customer_key, customer_id, valid_from, valid_to, previous_valid_to,
       CASE
         WHEN valid_from > valid_to THEN 'invalid_range'
         WHEN previous_valid_to IS NOT NULL AND valid_from <= previous_valid_to THEN 'overlap'
         WHEN previous_valid_to IS NOT NULL AND valid_from <> previous_valid_to + 1 THEN 'gap'
       END AS problem
FROM ordered_versions
WHERE valid_from > valid_to
   OR (
       previous_valid_to IS NOT NULL
       AND (valid_from <= previous_valid_to OR valid_from <> previous_valid_to + 1)
   );

-- Flag fact rows with missing dimension/parent keys, misaligned return keys,
-- or an order_date outside the assigned customer version's validity window.
CREATE OR REPLACE VIEW delta_dw.fact_orphans AS
SELECT 'fact_sales'::TEXT AS fact_table, fs.sales_order_id AS row_id,
       fs.line_no, fs.customer_key
FROM delta_dw.fact_sales fs
LEFT JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
LEFT JOIN delta_dw.dim_product p  ON p.product_key  = fs.product_key
LEFT JOIN delta_dw.dim_date od    ON od.date_key    = fs.order_date_key
LEFT JOIN delta_dw.dim_date sd    ON sd.date_key    = fs.ship_date_key
WHERE c.customer_key IS NULL
   OR p.product_key IS NULL
   OR od.full_date IS NULL
   OR sd.full_date IS NULL
   OR od.full_date NOT BETWEEN c.valid_from AND c.valid_to
UNION ALL
SELECT 'fact_returns'::TEXT AS fact_table, fr.return_id AS row_id,
       fr.line_no, fr.customer_key
FROM delta_dw.fact_returns fr
LEFT JOIN delta_dw.fact_sales fs
  ON fs.sales_order_id = fr.sales_order_id AND fs.line_no = fr.line_no
LEFT JOIN delta_dw.dim_customer c ON c.customer_key = fr.customer_key
LEFT JOIN delta_dw.dim_product p  ON p.product_key  = fr.product_key
LEFT JOIN delta_dw.dim_date rd    ON rd.date_key    = fr.return_date_key
LEFT JOIN delta_dw.dim_date od    ON od.date_key    = fs.order_date_key
WHERE fs.sales_order_id IS NULL
   OR c.customer_key IS NULL
   OR p.product_key IS NULL
   OR rd.full_date IS NULL
   OR od.full_date IS NULL
   OR fr.customer_key IS DISTINCT FROM fs.customer_key
   OR fr.product_key IS DISTINCT FROM fs.product_key
   OR od.full_date NOT BETWEEN c.valid_from AND c.valid_to;

DROP TABLE IF EXISTS tier3_pending_customer;
