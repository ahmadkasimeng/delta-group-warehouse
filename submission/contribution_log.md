# Contribution log

| Date | Person | What I did | Files |
|---|---|---|---|
| 2026-12-25 | Ahmed | Set up shared Git repo, froze initial `SCHEMA_CONTRACT.md`, wrote kickoff playbook & parallel workspace structure | `README.md`, `SCHEMA_CONTRACT.md`, `KICKOFF_GUIDE.md`, `RESPONSIBILITIES.md` |
| 2026-12-26 | Hager | Designed galaxy schema (`dim_date` with `fiscal_year`/`fiscal_month` INT, `fact_sales` with `unit_price`/`discount_pct`), built `dim_date` (catching Africa/Cairo DST 729-row bug), `dim_product`, and `dim_customer` SCD Type 2 in SQL | `submission/model.drawio`, `submission/model.png`, `submission/warehouse.sql` |
| 2026-12-26 | Ahmed | Reviewed Hager's branch, upgraded `model.drawio`/`model.png` to zero-crossing planar layout with `M`/`NA`/`DD`/`T2` badges, synced `SCHEMA_CONTRACT.md`, merged to `main` | `submission/model.drawio`, `submission/model.png`, `submission/warehouse.sql`, `SCHEMA_CONTRACT.md` |
| 2026-12-26 | Abdullah | Built sales and returns fact tables with SCD Type 2 customer matching, all 8 foreign keys, and the 8-row `kpi_slice`; implemented the idempotent `crm_today` load with `current_region`, the late-arriving `crm_late` split and fact re-keying, and both integrity views | `wip/sql/02_facts_and_kpi.sql`, `submission/warehouse.sql`, `wip/sql/tier2.sql`, `submission/tier2.sql`, `wip/sql/tier3.sql`, `submission/tier3.sql` |
