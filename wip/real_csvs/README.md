# Real CSV Exports (Exported by Role 6 → Refreshed by Role 5)

## CRITICAL TIMING RULE
Export the 5 tables from PostgreSQL (`delta_dw`) **AFTER running `warehouse.sql` + `tier2.sql`, and BEFORE running `tier3.sql`!**

- **Why after `tier2.sql`?** Power BI needs `dim_customer.current_region` for the Tier 2 matrix (`region` as it was vs. `current_region` as it is).
- **Why before `tier3.sql`?** `tier3.sql` retroactively moves `K-310` from Delta to Coast starting `2025-08-01`, which would change January 2026 Delta sales away from the Core self-check (`1,207.24`). `tier3.sql` is validated directly in PostgreSQL.

## How to Export in DBeaver (Role 6)
For each of the 5 tables in schema `delta_dw`:
- `dim_date` → `dim_date.csv`
- `dim_product` → `dim_product.csv`
- `dim_customer` → `dim_customer.csv`
- `fact_sales` → `fact_sales.csv`
- `fact_returns` → `fact_returns.csv`

Right-click table → **Export Data** → **CSV** → settings: **Comma (`,`) delimiter, Header ON, UTF-8 encoding** → save into this folder (`wip/real_csvs/`).

## Next Step (Role 5 — Power BI Developer)
Point `submission/report.pbix` to `wip/real_csvs/` (or overwrite your local source folder with these 5 files), click **Refresh**, verify all self-check numbers, filter `KPI` page to **January 2026** + **Delta**, and export `submission/kpi_page.png`.
