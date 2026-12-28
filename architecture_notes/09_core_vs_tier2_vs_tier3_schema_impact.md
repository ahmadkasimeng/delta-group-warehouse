# 09 — Core vs. Tier 2 vs. Tier 3: What Actually Changes the Model (`model.drawio`)?

## Quick Read (30-Second Version)
- **What `T2` on `model.png` means:** **`T2` = Tier 2** (NOT SCD Type 2!). The diagram shows `current_region` tagged `T2` purely to document the 1 column `tier2.sql` adds—**neither `tier2.sql` nor `tier3.sql` has been coded in SQL yet.**
- **Does Tier 3 change `model.drawio`?** **No!** Tier 3 adds **zero new tables and zero new columns** to the 5 star-schema tables. It only modifies **rows** (splitting `K-310` and re-keying facts), creates **2 QA views** (`dim_customer_problems`, `fact_orphans`), and adds a **3-sentence text note** (`design_note.md`).
- **Bottom line:** Your `model.drawio` and `model.png` are already **100% done** for Core, Tier 2, and Tier 3!

---

## Deep Dive (Layer-by-Layer Breakdown Across Core, Tier 2, and Tier 3)

| Layer | Changes to 5 Star-Schema Tables (`model.drawio`)? | SQL File | Power BI (`report.pbix`) | Docs |
|---|---|---|---|---|
| **Core (60%)** | Creates all **5 tables**, all PKs, and all **8 FKs** | `warehouse.sql` (`dim_*`, `fact_*`, `kpi_slice` view) | 7 relationships, 10 DAX measures, `KPI` page | `validation_sheet.csv`, `team_note.md`, `contribution_log.md` |
| **Tier 2 (15%)** | Adds **1 column only**: `dim_customer.current_region` *(already shown on `model.png` with `T2` badge!)* | `tier2.sql` (adds/populates `current_region` + idempotent `daily_load` for `crm_today`: `26 → 28` rows) | Adds 1 matrix (`region` vs. `current_region`) + 1 measure (`Net Sales by Ship Date` via `USERELATIONSHIP`) | — |
| **Tier 3 (15%)** | **None!** Zero new tables, zero new columns | `tier3.sql` (splits `K-310` in `dim_customer`: `28 → 29` rows; updates `customer_key` in `fact_sales` & `fact_returns`; creates 2 QA views: `dim_customer_problems`, `fact_orphans`) | **None!** (Do not re-export CSVs after `tier3.sql`!) | `design_note.md` (3 sentences on `Refunds` vs. `Net Sales` & `customer_id` vs. `customer_key`) |

### Why Views (`kpi_slice`, `dim_customer_problems`, `fact_orphans`) Aren't Drawn in `model.drawio`
- `model.drawio` is a **dimensional data model (star/galaxy schema)** showing the persistent **fact and dimension tables** and their **PK/FK relationships**.
- SQL **views** are saved queries layered *on top* of those tables (for reporting slices or data-quality assertions), not physical tables with foreign keys—so standard ER / Kimball diagrams omit them.

### Quick Sanity Check on `T2` vs. "Type 2"
- **SCD Type 2** = the **row-versioning pattern** built in **Core** (`warehouse.sql`): `valid_from`, `valid_to`, `is_current`, surrogate `customer_key`.
- **Tier 2 (`T2`)** = the **project grading tier** (`tier2.sql`) that adds the `current_region` column (turning Type 2 into hybrid **SCD Type 6**) and applies `crm_today` idempotently.
