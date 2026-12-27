# Ahmed's Personal Study Notes (Git-Ignored)

Local, private study notes collected while building the **Delta Group Data Warehouse**. Each file covers one focused concept with:
1. **Quick Read (30-Second Version)** — the simple mental model to stay moving.
2. **Deep Dive (Why It Actually Happens)** — full technical mechanics, examples from Delta Group's data, and pitfalls to avoid.

## Topic Index
1. [01 — Net Amount vs. Cost Amount (`Revenue` vs. `COGS`)](./01_net_amount_vs_cost_amount.md)
2. [02 — Additive (`M`) vs. Non-Additive (`NA`) Measures (`unit_price`, `discount_pct`)](./02_additive_vs_non_additive_measures.md)
3. [03 — Composite Foreign Keys & `UK` (`1 : 0..1` Relationships)](./03_composite_foreign_keys_and_uk.md)
4. [04 — Why `fact_returns` Copies `customer_key` & `product_key` (OLTP vs. OLAP, Fan-Outs & Power BI Filters)](./04_denormalizing_fact_returns_keys.md)
5. [05 — SCD Type 2, Role-Playing Dates, Return Dating & the Cairo DST Bug](./05_scd_type2_and_role_playing_dates.md)
6. [06 — Business Keys (`BK`), Surrogate Keys (`PK`), and When `BK` Is Also `UK`](./06_business_keys_vs_surrogate_keys_and_uk.md)
7. [07 — `region` vs. `current_region` (Type 2/3/6) & Why `valid_from`/`valid_to` Don't Link to `dim_date`](./07_scd2_region_vs_current_region_and_valid_dates.md)
8. [08 — The PostgreSQL `Africa/Cairo` DST Bug (729 Rows Instead of 730)](./08_postgres_cairo_dst_729_days_bug.md)
9. [09 — Core vs. Tier 2 vs. Tier 3: What Actually Changes `model.drawio`?](./09_core_vs_tier2_vs_tier3_schema_impact.md)
10. [10 — What Are `crm_log`, `crm_today`, and `crm_late`? (Core vs. Tier 2 vs. Tier 3)](./10_crm_log_vs_crm_today_vs_crm_late.md)
