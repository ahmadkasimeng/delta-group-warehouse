-- =============================================================================
-- Role 4: Tier 3 — Late-Arriving Change (crm_late) & Integrity Views
-- Owner : Role 4 (see RESPONSIBILITIES.md)
-- Runs  : Immediately AFTER submission/tier2.sql
-- Final : Copy verified script to submission/tier3.sql
-- =============================================================================

-- TODO 1: Apply delta_raw.crm_late (K-310 moved to Alexandria / Coast on 2025-08-01)
--   - Find the version in delta_dw.dim_customer that effective_date falls into.
--   - Split that version into before [old valid_from .. effective_date - 1]
--     and new [effective_date .. old valid_to] with next customer_key.
--   - Update is_current and current_region appropriately (total versions = 29).

-- TODO 2: Re-key affected delta_dw.fact_sales rows
--   - Re-assign customer_key based on order_date BETWEEN valid_from AND valid_to.
--   - Target: 43 sales lines of K-310 worth 2,201.83 move from Delta to Coast.

-- TODO 3: Keep each return on the customer_key of its original sale
--   - Update delta_dw.fact_returns.customer_key from delta_dw.fact_sales
--     via (sales_order_id, line_no).

-- TODO 4: Create integrity views in delta_dw (BOTH must return 0 rows!)
--   - delta_dw.dim_customer_problems: versions with a gap or an overlap
--   - delta_dw.fact_orphans: fact_sales/fact_returns rows whose customer_key
--     does not exist or whose order_date falls outside [valid_from, valid_to]
