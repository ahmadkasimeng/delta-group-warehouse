-- =============================================================================
-- Role 2: Core Dimensions (Part 1 of warehouse.sql)
-- Owner : Role 2 (see RESPONSIBILITIES.md)
-- Spec  : Follow exact table/column/type names in SCHEMA_CONTRACT.md
-- Merge : Combined with wip/sql/02_facts_and_kpi.sql -> submission/warehouse.sql
-- =============================================================================

-- TODO 0: Reset and create schema delta_dw
-- DROP SCHEMA IF EXISTS delta_dw CASCADE;
-- CREATE SCHEMA delta_dw;

-- STATUS: Completed by Hager and merged into submission/warehouse.sql!
--         Keep this file synced with SCHEMA_CONTRACT.md for reference.
--
-- TODO 1: delta_dw.dim_date
--   - 730 rows starting 2025-01-01 through 2026-12-31 (use integer series 0..729 to avoid Africa/Cairo DST bug!)
--   - PK: date_key (YYYYMMDD integer, e.g., 20260115)
--   - Columns: date_key, full_date, year, quarter, month, month_name,
--              year_month, day_name, is_weekend, fiscal_year (INT), fiscal_month (INT 1..12)
--   - Fiscal year starts Oct 1, named by ending year (Oct 2025 -> fiscal_year = 2026, fiscal_month = 1)
--   - Weekend = Friday and Saturday

-- TODO 2: delta_dw.dim_product
--   - 4 rows from delta_raw.products with surrogate PK product_key
--   - Columns: product_key, product_code, product_name, category, list_price

-- TODO 3: delta_dw.dim_customer (SCD Type 2)
--   - Source: delta_raw.crm_log (38 raw rows -> 26 versions of 20 customers)
--   - Deduplicate exact duplicate rows; ignore phone-only changes
--   - Start a new version ONLY when city, region, or channel changes
--   - Columns: customer_key (ROW_NUMBER ordered by customer_id, valid_from),
--              customer_id, customer_name, city, region, channel,
--              valid_from, valid_to ('9999-12-31' for latest), is_current
--   - Note: Do NOT add current_region here; Role 4 adds it in tier2.sql.
