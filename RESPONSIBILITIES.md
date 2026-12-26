# Team Responsibilities & Live Progress Tracker

> **How we work (Dynamic Assignment):**
> - **Claim open tasks dynamically:** Put your name next to any open track below (and commit or ping the group) so nobody duplicates work.
> - **Everyone writes part of the build:** Make sure every one of the 6 team members owns at least one concrete technical/build deliverable and adds a daily line to [`submission/contribution_log.md`](./submission/contribution_log.md) *(one line per person per day)*.
> - **Extra help is welcome:** If you finish early and help another track, log it in the **Extra Contributions / Stretch Help** table at the bottom so it's credited in `team_note.md`.

**Team Name:** `________________` *(replace before creating `Sprint3_Project_TeamName.zip`)*
**Deadline:** Sunday, 27 December 2026 — 11:59 PM (Cairo) *(internal freeze target: 9:00 PM)*

---

## Work Tracks & Live Status

| Track # | Track / Role | Assigned To | Deliverables | Working / Output Files | Status |
|---|---|---|---|---|---|
| **1A** | **Data Model (Galaxy Diagram)** | **Hager** *(layout polish: Ahmed)* | Star/galaxy diagram, all PKs & 8 FKs, grains, active/inactive date links, exported 2x PNG | `submission/model.drawio`, `submission/model.png` | `[x] Done (merged to main)` |
| **1B** | **Walkthrough Reporter** | `[Open — claim me!]` | Record ≤5-min walkthrough video (5 ordered steps) + link/filename | `submission/walkthrough.txt` + video | `[ ] Open` |
| **2** | **Warehouse SQL — Core Dimensions** | **Hager** | `dim_date` (730 rows, `fiscal_year INT`, `fiscal_month INT`, Cairo DST fix), `dim_product` (4 rows), `dim_customer` SCD Type 2 (26 versions) | `submission/warehouse.sql` *(dims section)* | `[x] Done (merged to main)` |
| **3** | **Warehouse SQL — Core Facts & KPIs** | **Abdullah** *(QA cleanup: Ahmed)* | `fact_sales` (1,099 rows incl. `unit_price`, `discount_pct`), `fact_returns` (97 rows), all 8 FKs, and `kpi_slice` view | `wip/sql/02_facts_and_kpi.sql`, `submission/warehouse.sql` | `[x] Done (merged to main)` |
| **4** | **Warehouse SQL — Tier 2 & Tier 3** | **Abdullah** *(QA fixes: Ahmed)* | `current_region`, idempotent `daily_load` (`crm_today`), `crm_late` split + re-keying + `current_region` refresh, integrity views (`dim_customer_problems`, `fact_orphans`) | `wip/sql/tier2.sql`, `wip/sql/tier3.sql`, `submission/tier2.sql`, `submission/tier3.sql` | `[x] Done (merged to main)` |
| **5** | **Power BI Developer (Core + Tier 2)** | `[Open — claim me!]` | `report.pbix` (7 relationships, Date table, 11 DAX measures, `KPI` page + Tier 2 matrix) + `kpi_page.png` *(5 real CSVs are ALREADY exported in `wip/real_csvs/`!)* | `wip/real_csvs/*` → `submission/report.pbix`, `submission/kpi_page.png` | `[ ] Open (real CSVs ready now!)` |
| **6** | **Team Lead, QA Validator & Design Notes** | **Ahmed** | Repo & Schema Contract, branch reviews & fixes, `verify_all.sql` empty-DB Postgres run, DBeaver CSV exports, `validation_sheet.csv`, `design_note.md`, `team_note.md`, `contribution_log.md`, final ZIP upload | `wip/qa/verify_all.sql`, `wip/notes/data_profiling_notes.md`, `wip/real_csvs/*`, `submission/validation_sheet.csv`, `submission/design_note.md`, `submission/team_note.md`, `submission/contribution_log.md` | `[~] In progress` |

---

## Handoff Checkpoints (Dependencies)

| Checkpoint | From → To | What gets handed off | Done? |
|---|---|---|---|
| **H0 (Model & Dims)** | Hager & Ahmed → Team | Polished `submission/model.drawio` + `model.png`, updated `SCHEMA_CONTRACT.md`, and live 3 dimensions in `submission/warehouse.sql` | `[x]` |
| **H1 (Stub CSVs)** | ~~Skipped~~ | No longer needed — full SQL is done; Power BI loads real CSVs directly from H3 | `[-]` |
| **H2 (Core + Tiers SQL)** | Abdullah & Ahmed → Track 6 | Complete `submission/warehouse.sql`, `submission/tier2.sql`, `submission/tier3.sql` + `wip/qa/verify_all.sql` merged to `main` | `[x]` |
| **H3 (Live QA & Real CSVs)** | Track 6 → Track 5 | Live Postgres QA passed (Core + Tier 2 ×2 + Tier 3 ×2) & 5 real CSVs exported to `wip/real_csvs/` (after `tier2.sql`, before `tier3.sql`) | `[x]` |
| **H4 (Power BI Report)** | Track 5 → Track 6 | Complete `submission/report.pbix` + `submission/kpi_page.png` for `validation_sheet.csv` sign-off | `[ ]` |
| **H5 (Walkthrough)** | Track 6 → Track 1B | Approved final files + "1 bug found & fixed" story (Cairo DST 729-row fix or Tier 3 `K-310` stale `current_region` catch) for the ≤5-min video | `[ ]` |

---

## Extra Contributions / Stretch Help Log
*(Log any cross-track reviews, debugging, pairing, or extra work here so it's credited in `submission/contribution_log.md` and `submission/team_note.md`.)*

| Date | Member | Helped With | Files / Notes |
|---|---|---|---|
| 2026-12-26 | Ahmed | Refactored `model.drawio` into zero-crossing planar layout incorporating Hager's full schema (`quarter`, `fiscal_year INT`, `fiscal_month INT`, `unit_price`, `discount_pct`, `M`/`NA`/`DD` badges) & synced `SCHEMA_CONTRACT.md` | `submission/model.drawio`, `submission/model.png`, `SCHEMA_CONTRACT.md` |
| 2026-12-26 | Ahmed | Rigorously reviewed Abdullah's SQL branch; fixed stale `current_region` for `K-310` after Tier 3 split, hardened `fact_orphans`/`dim_customer_problems`/temp tables, simplified `kpi_slice` refunds join, and wrote `wip/qa/verify_all.sql` | `submission/warehouse.sql`, `submission/tier2.sql`, `submission/tier3.sql`, `wip/sql/*`, `wip/qa/verify_all.sql` |
