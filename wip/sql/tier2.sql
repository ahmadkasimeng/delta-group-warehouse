-- =============================================================================
-- Role 4: Tier 2 — current_region & Re-runnable daily_load (crm_today)
-- Owner : Role 4 (see RESPONSIBILITIES.md)
-- Runs  : Immediately AFTER submission/warehouse.sql
-- Final : Copy verified script to submission/tier2.sql
-- =============================================================================

-- TODO (a): Add column current_region to delta_dw.dim_customer (IF NOT EXISTS
--           so this script is safe to re-run!) and populate every version of
--           each customer with the region of that customer's current version.

-- TODO (b): Re-runnable (idempotent) daily load applying delta_raw.crm_today:
--   - Only apply rows whose tracked attributes (city, region, channel) differ
--     from the customer's current version AND have not already been applied.
--   - Close the current version on (effective_date - 1), set is_current = FALSE.
--   - Insert the new version with next customer_key, valid_from = effective_date,
--     valid_to = DATE '9999-12-31', is_current = TRUE.
--   - Running tier2.sql a second time MUST change nothing (still 28 versions).

-- TODO (c): Refresh current_region on delta_dw.dim_customer again after the load.

-- Self-check targets (Jan 2026, Delta):
--   - dim_customer versions = 28 (unchanged on 2nd run)
--   - Net Sales by current_region (as it is TODAY) = 1,137.94
--   - Net Sales by region (as it was)              = 1,207.24
--   - Net Sales by ship_date_key                   = 1,417.50
