-- =============================================================================
-- Role 6 (Ahmed): Internal QA & Self-Check Verification Script
-- NOTE: Internal QA tool only — DO NOT include inside Sprint3_Project_TeamName.zip!
--
-- How to run in DBeaver (clean-room empty-DB test):
--   1. Run starter/sql/00_setup_raw.sql
--   2. Run starter/sql/01_check_project.sql
--   3. Run submission/warehouse.sql         -> then run SECTION A below
--   4. Run submission/tier2.sql (1st time)  -> then run SECTION B below
--   5. Run submission/tier2.sql (2nd time!) -> re-run SECTION B (must be identical!)
--      *** EXPORT the 5 real CSVs into wip/real_csvs/ RIGHT HERE before Tier 3! ***
--   6. Run submission/tier3.sql (1st time)  -> then run SECTION C below
--   7. Run submission/tier3.sql (2nd time!) -> re-run SECTION C (must be identical!)
-- =============================================================================


-- =============================================================================
-- SECTION A: Run right after submission/warehouse.sql
-- =============================================================================

-- A1. Built-in starter check (all 7 rows must say 'passed')
SELECT * FROM delta_raw.check_project();

-- A2. Inspect all 8 rows of delta_dw.kpi_slice vs. brief targets (Jan 2026, Delta)
WITH expected (kpi, expected_value) AS (
    VALUES
        ('Net Sales',           1207.24::NUMERIC(12,2)),
        ('Orders',                13.00::NUMERIC(12,2)),
        ('Average Order Value',   92.86::NUMERIC(12,2)),
        ('Net Sales LY',         757.29::NUMERIC(12,2)),
        ('Gross Margin %',        38.34::NUMERIC(12,2)),
        ('Refunds',              120.13::NUMERIC(12,2)),
        ('Return Rate %',          9.95::NUMERIC(12,2)),
        ('Net Sales FYTD',      5832.00::NUMERIC(12,2))
)
SELECT e.kpi,
       e.expected_value,
       k.value AS actual_value,
       CASE WHEN k.value = e.expected_value THEN 'PASS' ELSE 'FAIL' END AS status
FROM expected e
LEFT JOIN delta_dw.kpi_slice k ON k.kpi = e.kpi;

-- A3. Q1 2026 (Jan-Mar) distinct customer_id MUST be 20 (vs. 21 by customer_key)
SELECT COUNT(DISTINCT c.customer_id) AS distinct_customers_by_id,
       COUNT(DISTINCT fs.customer_key) AS distinct_version_keys,
       CASE
           WHEN COUNT(DISTINCT c.customer_id) = 20
            AND COUNT(DISTINCT fs.customer_key) = 21 THEN 'PASS'
           ELSE 'FAIL'
       END AS status
FROM delta_dw.fact_sales fs
JOIN delta_dw.dim_date d ON d.date_key = fs.order_date_key
JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
WHERE d.year_month BETWEEN '2026-01' AND '2026-03';


-- =============================================================================
-- SECTION B: Run after submission/tier2.sql (Run #1 AND Run #2!)
-- REMINDER: Export the 5 CSVs to wip/real_csvs/ right after SECTION B passes!
-- =============================================================================

WITH checks AS (
    SELECT 'dim_customer versions = 28' AS check_name,
           (SELECT COUNT(*)::NUMERIC FROM delta_dw.dim_customer) AS actual_value,
           28::NUMERIC AS expected_value
    UNION ALL
    SELECT 'Jan 2026 Delta Net Sales (current_region / TODAY)',
           (SELECT ROUND(SUM(fs.net_amount), 2)
            FROM delta_dw.fact_sales fs
            JOIN delta_dw.dim_date d ON d.date_key = fs.order_date_key
            JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
            WHERE d.year_month = '2026-01' AND c.current_region = 'Delta'),
           1137.94
    UNION ALL
    SELECT 'Jan 2026 Delta Net Sales (region / as it was)',
           (SELECT ROUND(SUM(fs.net_amount), 2)
            FROM delta_dw.fact_sales fs
            JOIN delta_dw.dim_date d ON d.date_key = fs.order_date_key
            JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
            WHERE d.year_month = '2026-01' AND c.region = 'Delta'),
           1207.24
    UNION ALL
    SELECT 'Jan 2026 Delta Net Sales (by ship_date_key)',
           (SELECT ROUND(SUM(fs.net_amount), 2)
            FROM delta_dw.fact_sales fs
            JOIN delta_dw.dim_date d ON d.date_key = fs.ship_date_key
            JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
            WHERE d.year_month = '2026-01' AND c.region = 'Delta'),
           1417.50
    UNION ALL
    SELECT 'Stale current_region rows (must be 0)',
           (SELECT COUNT(*)::NUMERIC
            FROM delta_dw.dim_customer h
            JOIN delta_dw.dim_customer cur
              ON cur.customer_id = h.customer_id AND cur.is_current
            WHERE h.current_region IS DISTINCT FROM cur.region),
           0
)
SELECT check_name, expected_value, actual_value,
       CASE WHEN actual_value = expected_value THEN 'PASS' ELSE 'FAIL' END AS status
FROM checks;


-- =============================================================================
-- SECTION C: Run after submission/tier3.sql (Run #1 AND Run #2!)
-- =============================================================================

WITH checks AS (
    SELECT 'dim_customer versions = 29' AS check_name,
           (SELECT COUNT(*)::NUMERIC FROM delta_dw.dim_customer) AS actual_value,
           29::NUMERIC AS expected_value
    UNION ALL
    SELECT 'K-310 sales lines in Coast = 43',
           (SELECT COUNT(*)::NUMERIC
            FROM delta_dw.fact_sales fs
            JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
            WHERE c.customer_id = 'K-310' AND c.region = 'Coast'),
           43
    UNION ALL
    SELECT 'K-310 sales amount in Coast = 2201.83',
           (SELECT ROUND(SUM(fs.net_amount), 2)
            FROM delta_dw.fact_sales fs
            JOIN delta_dw.dim_customer c ON c.customer_key = fs.customer_key
            WHERE c.customer_id = 'K-310' AND c.region = 'Coast'),
           2201.83
    UNION ALL
    SELECT 'K-310 returns in Coast = 2',
           (SELECT COUNT(*)::NUMERIC
            FROM delta_dw.fact_returns fr
            JOIN delta_dw.dim_customer c ON c.customer_key = fr.customer_key
            WHERE c.customer_id = 'K-310' AND c.region = 'Coast'),
           2
    UNION ALL
    SELECT 'Stale current_region rows after Tier 3 (must be 0!)',
           (SELECT COUNT(*)::NUMERIC
            FROM delta_dw.dim_customer h
            JOIN delta_dw.dim_customer cur
              ON cur.customer_id = h.customer_id AND cur.is_current
            WHERE h.current_region IS DISTINCT FROM cur.region),
           0
    UNION ALL
    SELECT 'delta_dw.dim_customer_problems rows = 0',
           (SELECT COUNT(*)::NUMERIC FROM delta_dw.dim_customer_problems),
           0
    UNION ALL
    SELECT 'delta_dw.fact_orphans rows = 0',
           (SELECT COUNT(*)::NUMERIC FROM delta_dw.fact_orphans),
           0
)
SELECT check_name, expected_value, actual_value,
       CASE WHEN actual_value = expected_value THEN 'PASS' ELSE 'FAIL' END AS status
FROM checks;

-- Inspect K-310 versions directly (both rows must show current_region = 'Coast')
SELECT customer_key, customer_id, city, region, valid_from, valid_to, is_current, current_region
FROM delta_dw.dim_customer
WHERE customer_id = 'K-310'
ORDER BY valid_from;
