# Team Responsibilities & Live Progress Tracker

**Team Name:** `[INSERT TEAM NAME]` *(replace before creating `Sprint3_Project_TeamName.zip`)*
**Deadline:** Sunday, 27 December 2026 — 11:59 PM (Cairo) *(internal freeze target: 9:00 PM)*

---

## Final 6-Member Assignments & Status

| Track # | Role | Assigned To | Deliverables | Output Files | Status |
|---|---|---|---|---|---|
| **1A + 2** | **Data Modeler & Core Dimensions SQL** | **Hager Osama El-Sayed** | Galaxy schema design + `dim_date` (Cairo DST fix), `dim_product`, `dim_customer` SCD Type 2 | `submission/model.drawio`, `submission/model.png`, `submission/warehouse.sql` | `[x] Done` |
| **3 + 4** | **Core Facts, KPIs & Tier 2/3 SQL** | **Abdullah Mahrous** | `fact_sales`, `fact_returns`, 8 FKs, `kpi_slice`, `tier2.sql`, `tier3.sql` | `submission/warehouse.sql`, `submission/tier2.sql`, `submission/tier3.sql` | `[x] Done` |
| **5** | **Power BI Developer (Core + Tier 2)** | **Abanoub Emad Attia** | `report.pbix` (7 relationships, 11 DAX measures, 2-decimal `KPI` page + Tier 2 matrix & Ship Date) + `kpi_page.png` | `submission/report.pbix`, `submission/kpi_page.png` | `[~] Approved — awaiting PR push` |
| **6** | **Team Lead & Technical QA Engineer** | **Ahmed Ibrahim Kasim** | Repo & `SCHEMA_CONTRACT.md`, diagram planar layout polish, SQL QA & Tier 3 `K-310` fix, live Postgres QA + CSV exports, `validation_sheet.csv`, `design_note.md`, final ZIP upload | `SCHEMA_CONTRACT.md`, `wip/qa/verify_all.sql`, `wip/real_csvs/*`, `submission/validation_sheet.csv`, `submission/design_note.md`, `submission/team_note.md` | `[~] Ready for final ZIP` |
| **1B** | **Walkthrough Reporter** | **Abdullah Ghiath Kossay Elkhateeb** *(confirm/swap)* | Record ≤5-min screen walkthrough (using `wip/notes/walkthrough_script.md`), upload video (public view link), update `walkthrough.txt` | `submission/walkthrough.txt` + video | `[ ] To do today` |
| **7** | **Independent Final QA & Rubric Reviewer** | **Ahmed Ibrahim Ali Osman** *(confirm/swap)* | Independent clean empty-DB re-run, verify Power BI numbers vs `validation_sheet.csv`, proofread `design_note.md` & `team_note.md`, sign off 12-file ZIP | `submission/README.md`, `submission/validation_sheet.csv`, `submission/team_note.md` | `[ ] To do today` |

---

## Handoff Checkpoints

| Checkpoint | Status |
|---|---|
| **H0:** Model (`model.drawio` + `model.png`) & 3 Core Dimensions merged | `[x]` |
| **H2:** Facts, 8 FKs, `kpi_slice`, Tier 2 & Tier 3 SQL fixed & merged | `[x]` |
| **H3:** Live Postgres QA passed (Core + Tier 2 ×2 + Tier 3 ×2) & 5 real CSVs exported | `[x]` |
| **H4:** Abanoub's updated `report.pbix` & `kpi_page.png` pushed & merged | `[ ]` *(visually verified — awaiting push)* |
| **H5:** ≤5-min walkthrough recorded & linked in `submission/walkthrough.txt` | `[ ]` |
| **H6:** Final 12-file `Sprint3_Project_TeamName.zip` verified & uploaded on LMS | `[ ]` |
