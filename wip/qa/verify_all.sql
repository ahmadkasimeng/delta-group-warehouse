-- =============================================================================
-- Role 6 (Ahmed): Internal QA & Self-Check Verification Script
-- NOTE: Internal QA tool only — DO NOT include inside Sprint3_Project_TeamName.zip!
-- =============================================================================

-- -----------------------------------------------------------------------------
-- SECTION A: Run right after submission/warehouse.sql
-- -----------------------------------------------------------------------------
-- 1. Built-in project check (all 7 rows must say 'passed')
SELECT * FROM delta_raw.check_project();

-- 2. Verify all 8 rows of delta_dw.kpi_slice (Jan 2026, Delta):
--    Net Sales 1207.24 | Orders 13 | AOV 92.86 | LY 757.29
--    Gross Margin % 38.34 | Refunds 120.13 | Return Rate % 9.95 | FYTD 5832.00
-- TODO: Write SELECT * FROM delta_dw.kpi_slice;

-- 3. Verify Q1 2026 (Jan-Mar) distinct customer count = 20 by customer_id (not 21)
-- TODO: Write check query against delta_dw.fact_sales + dim_customer + dim_date


-- -----------------------------------------------------------------------------
-- SECTION B: Run right after submission/tier2.sql (AND again after a 2nd run!)
-- -----------------------------------------------------------------------------
-- 1. dim_customer version count = 28
-- 2. Jan 2026 Delta Net Sales:
--      - by current_region (TODAY) = 1137.94
--      - by region (as it was)     = 1207.24
--      - by ship_date_key          = 1417.50
-- TODO: Write Tier 2 verification queries
-- REMINDER: Export the 5 real CSVs to wip/real_csvs/ RIGHT HERE before Tier 3!


-- -----------------------------------------------------------------------------
-- SECTION C: Run right after submission/tier3.sql
-- -----------------------------------------------------------------------------
-- 1. dim_customer version count = 29
-- 2. K-310 sales lines in Coast (from 2025-08-01 onward): 43 lines, SUM = 2201.83
-- 3. SELECT count(*) FROM delta_dw.dim_customer_problems;  -- must be 0
-- 4. SELECT count(*) FROM delta_dw.fact_orphans;           -- must be 0
-- TODO: Write Tier 3 verification queries
