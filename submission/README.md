# Final Submission Checklist (Do NOT Include This README in the ZIP!)

Before zipping into **`Sprint3_Project_TeamName.zip`** and uploading on the LMS (**Sunday 27 December 2026, 11:59 PM Cairo**), verify every single item below:

## Exact Files to Include in `Sprint3_Project_TeamName.zip` (12 Files)

### Core (9 files — 60% Scope)
- [x] `model.drawio` *(merged to `main` — verified 1-to-1 parity with `warehouse.sql`)*
- [x] `model.png` *(merged to `main` — verified 1-to-1 parity with `warehouse.sql`)*
- [x] `warehouse.sql` *(verified live on Postgres 19 / `Africa/Cairo`: 7/7 `check_project()` passed, 8/8 `kpi_slice` PASS, Q1 2026 20/21 PASS)*
- [ ] `report.pbix` *(visually approved — awaiting Abanoub's PR push & merge)*
- [ ] `kpi_page.png` *(visually approved — all 8 KPIs + Tier 2 matrix/Ship Date at 2 decimals; awaiting Abanoub's PR push & merge)*
- [x] `validation_sheet.csv` *(all 8 KPIs reconciled against live `kpi_slice` and approved `kpi_page.png` — `0.00` diff on all 8 rows!)*
- [ ] `walkthrough.txt` *(script ready in `wip/notes/walkthrough_script.md` — record ≤5-min video and paste public link)*
- [ ] `team_note.md` *(drafted with all 6 names & 3 data-backed decisions — insert official `Team name:` & confirm final roles)*
- [ ] `contribution_log.md` *(updated through 2026-12-27 — replace the 2 `[UPDATE ONCE DONE]` lines after Walkthrough & Final QA finish)*

### Higher Tiers (3 files — 30% Scope)
- [x] `tier2.sql` *(verified live on Postgres 19: 5/5 PASS on Run #1 & Run #2 — 0 rows changed on 2nd run, 28 versions)*
- [x] `tier3.sql` *(verified live on Postgres 19: 7/7 PASS on Run #1 & Run #2 — 29 versions, 43 lines / `2,201.83`, 2 returns, `K-310` `current_region = 'Coast'`, 0 problems/orphans)*
- [x] `design_note.md` *(exact 3 data-backed sentences covering `Refunds` vs. `Net Sales` & `customer_id` vs. `customer_key`)*

## Final Sanity Checks
- [ ] Did we **exclude** `submission/README.md`, `wip/`, `starter/`, and stub CSVs from the ZIP?
- [ ] Are the 12 files directly inside `Sprint3_Project_TeamName.zip` with exact spelling and lowercase names?
- [ ] Does `model.png` match every table, PK, and all 8 FKs in `warehouse.sql`?
