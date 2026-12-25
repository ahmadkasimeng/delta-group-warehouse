# Team Responsibilities & Initial Assignments

> **How to use this file:**
> - **Team Lead:** Fill in each teammate's name and contact/GitHub handle below during kickoff.
> - **Initial Base Work:** Every member owns at least one core technical deliverable below (so everyone writes part of the build and shows clear work in `submission/contribution_log.md`).
> - **Flexible / Extra Help:** These are **starting assignments**, not hard walls. If you finish early or want to help another track, log it in the **Extra Contributions / Stretch Help** table at the bottom so your work is credited in `team_note.md` and `contribution_log.md`.

**Team Name:** `________________` *(replace before creating `Sprint3_Project_TeamName.zip`)*
**Deadline:** Sunday, 27 December 2026 — 11:59 PM (Cairo) *(internal freeze target: 9:00 PM)*

---

## Base Assignments (6 Members)

| Role # | Role Title | Assigned To (Name) | Initial Base Deliverables | Working Files | Status |
|---|---|---|---|---|---|
| **1** | **Data Modeler & Walkthrough Reporter** | `[TBD]` | 5 stub CSVs (first 10 min!), star schema diagram + grains + 8 FKs, ≤5-min walkthrough video | `wip/stub_csvs/*`, `submission/model.drawio`, `submission/model.png`, `submission/walkthrough.txt` | `[ ] Not started` |
| **2** | **Warehouse SQL — Core Dimensions** | `[TBD]` | `dim_date` (730 rows, FY Oct 1, Fri/Sat), `dim_product` (4 rows), `dim_customer` SCD Type 2 (26 versions) | `wip/sql/01_dims.sql` → merged into `submission/warehouse.sql` | `[ ] Not started` |
| **3** | **Warehouse SQL — Core Facts & KPIs** | `[TBD]` | `fact_sales` (1,099 rows), `fact_returns` (97 rows), all 8 FKs, `kpi_slice` view, assemble `warehouse.sql` | `wip/sql/02_facts_and_kpi.sql` → `submission/warehouse.sql` | `[ ] Not started` |
| **4** | **Warehouse SQL — Tier 2 & Tier 3** | `[TBD]` | `current_region`, idempotent `daily_load` (`crm_today`), `crm_late` split + re-keying, integrity views (`dim_customer_problems`, `fact_orphans`) | `wip/sql/tier2.sql`, `wip/sql/tier3.sql` → `submission/tier2.sql`, `submission/tier3.sql` | `[ ] Not started` |
| **5** | **Power BI Developer (Core + Tier 2)** | `[TBD]` | `report.pbix` (built on stub CSVs, refreshed on real CSVs): 7 relationships, Date table, 11 DAX measures, `KPI` page + Tier 2 matrix, `kpi_page.png` | `submission/report.pbix`, `submission/kpi_page.png` | `[ ] Not started` |
| **6** | **Team Lead, QA Validator & Design Notes** | **Ahmed** | Kickoff & Schema Contract, `delta_raw` profiling, clean-room empty-DB tests, DBeaver CSV exports, `validation_sheet.csv`, `design_note.md`, `team_note.md`, `contribution_log.md`, final ZIP upload | `wip/qa/verify_all.sql`, `wip/notes/data_profiling_notes.md`, `wip/real_csvs/*`, `submission/validation_sheet.csv`, `submission/design_note.md`, `submission/team_note.md`, `submission/contribution_log.md` | `[ ] In progress` |

> **Optional Swap:** If Ahmed prefers taking **Role 3 (Core Facts & KPIs SQL)** alongside Team Lead duties, swap Role 3 and Role 6 names above—keep all file ownership and checklists unchanged.

---

## Handoff Checkpoints (Dependencies)

| Checkpoint | From → To | What gets handed off | Done? |
|---|---|---|---|
| **H1 (Wave 0 + 10 min)** | Role 1 → Role 5 | 5 stub CSVs in `wip/stub_csvs/` matching `SCHEMA_CONTRACT.md` | `[ ]` |
| **H2 (End of Wave 1)** | Role 2 → Role 3 | Verified `wip/sql/01_dims.sql` ready to merge into `submission/warehouse.sql` | `[ ]` |
| **H3 (Wave 2 Start)** | Role 3 & Role 4 → Role 6 | Merged `submission/warehouse.sql`, `submission/tier2.sql`, `submission/tier3.sql` for empty-DB QA | `[ ]` |
| **H4 (Wave 2 Mid)** | Role 6 → Role 5 | 5 real CSVs in `wip/real_csvs/` (exported **after `tier2.sql`, before `tier3.sql`**) | `[ ]` |
| **H5 (Wave 2 End)** | Role 5 → Role 6 | Refreshed `submission/report.pbix` + `submission/kpi_page.png` for `validation_sheet.csv` sign-off | `[ ]` |
| **H6 (Wave 3)** | Role 6 → Role 1 | Approved final files + "1 bug found & fixed" story for the walkthrough recording | `[ ]` |

---

## Extra Contributions / Stretch Help Log
*(If anyone helps another teammate, reviews SQL/DAX, pairs on debugging, or takes on extra tasks, add a row here so it makes it into `contribution_log.md` and `team_note.md`.)*

| Date | Member | Helped With | Files / Notes |
|---|---|---|---|
| | | | |
