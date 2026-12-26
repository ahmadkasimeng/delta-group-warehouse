-- Role 4: Tier 2 current-region snapshot and idempotent CRM daily load.
-- Run after submission/warehouse.sql. Safe to run repeatedly.

ALTER TABLE delta_dw.dim_customer
    ADD COLUMN IF NOT EXISTS current_region TEXT;

-- Initialize/refresh the as-is region on every historical version.
UPDATE delta_dw.dim_customer AS historical
SET current_region = current_version.region
FROM delta_dw.dim_customer AS current_version
WHERE current_version.customer_id = historical.customer_id
  AND current_version.is_current
  AND historical.current_region IS DISTINCT FROM current_version.region;

-- Stage only genuinely new tracked changes that have not already been loaded.
DROP TABLE IF EXISTS tier2_pending_customers;
CREATE TEMP TABLE tier2_pending_customers AS
SELECT DISTINCT ON (t.customer_id, t.effective_date)
       t.customer_id, t.customer_name, t.city, t.region, t.channel, t.effective_date
FROM delta_raw.crm_today AS t
JOIN delta_dw.dim_customer AS c ON c.customer_id = t.customer_id AND c.is_current
WHERE (c.city, c.region, c.channel) IS DISTINCT FROM (t.city, t.region, t.channel)
  AND t.effective_date > c.valid_from
  AND NOT EXISTS (
      SELECT 1 FROM delta_dw.dim_customer already
      WHERE already.customer_id = t.customer_id AND already.valid_from = t.effective_date
  )
ORDER BY t.customer_id, t.effective_date;

UPDATE delta_dw.dim_customer AS c
SET valid_to = p.effective_date - 1,
    is_current = FALSE
FROM tier2_pending_customers AS p
WHERE c.customer_id = p.customer_id
  AND c.is_current
  AND p.effective_date > c.valid_from;

INSERT INTO delta_dw.dim_customer (
    customer_key, customer_id, customer_name, city, region, channel,
    valid_from, valid_to, is_current, current_region
)
SELECT (SELECT COALESCE(MAX(customer_key), 0) FROM delta_dw.dim_customer)
         + ROW_NUMBER() OVER (ORDER BY p.customer_id, p.effective_date),
       p.customer_id, p.customer_name, p.city, p.region, p.channel,
       p.effective_date, DATE '9999-12-31', TRUE, p.region
FROM tier2_pending_customers AS p
WHERE NOT EXISTS (
    SELECT 1 FROM delta_dw.dim_customer already
    WHERE already.customer_id = p.customer_id AND already.valid_from = p.effective_date
);

DROP TABLE tier2_pending_customers;

-- Refresh all historical rows after changes have been applied.
UPDATE delta_dw.dim_customer AS historical
SET current_region = current_version.region
FROM delta_dw.dim_customer AS current_version
WHERE current_version.customer_id = historical.customer_id
  AND current_version.is_current
  AND historical.current_region IS DISTINCT FROM current_version.region;
