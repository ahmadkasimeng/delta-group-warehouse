# Final Submission Checklist (Do NOT Include This README in the ZIP!)

Before zipping into **`Sprint3_Project_TeamName.zip`** and uploading on the LMS (**Sunday 27 December 2026, 11:59 PM Cairo**), verify every single item below:

## Exact Files to Include in `Sprint3_Project_TeamName.zip` (12 Files)

### Core (9 files — 60% Scope)
- [x] `model.drawio` *(merged to `main` — verified 1-to-1 parity with `warehouse.sql`)*
- [x] `model.png` *(merged to `main` — verified 1-to-1 parity with `warehouse.sql`)*
- [x] `warehouse.sql` *(verified live on Postgres 19 / `Africa/Cairo`: 7/7 `check_project()` passed, 8/8 `kpi_slice` PASS, Q1 2026 20/21 PASS)*
- [ ] `report.pbix` *(refreshed on `wip/real_csvs/` exported after `tier2.sql` and before `tier3.sql`)*
- [ ] `kpi_page.png` *(page named `KPI`, filtered to **January 2026** and **Delta**)*
- [ ] `validation_sheet.csv` *(all 8 KPIs filled; `difference = 0.00` or explained in 1 sentence)*
- [ ] `walkthrough.txt` *(link or filename of ≤5-min recording following the 5 ordered steps)*
- [ ] `team_note.md` *(team name, all 6 members' roles/work, 3 proudest decisions backed by data facts)*
- [ ] `contribution_log.md` *(1 line per person per day for all 6 members)*

### Higher Tiers (3 files — 30% Scope)
- [x] `tier2.sql` *(verified live on Postgres 19: 5/5 PASS on Run #1 & Run #2 — 0 rows changed on 2nd run, 28 versions)*
- [x] `tier3.sql` *(verified live on Postgres 19: 7/7 PASS on Run #1 & Run #2 — 29 versions, 43 lines / `2,201.83`, 2 returns, `K-310` `current_region = 'Coast'`, 0 problems/orphans)*
- [ ] `design_note.md` *(3 clean sentences; remove the HTML comment block before zipping)*

## Final Sanity Checks
- [ ] Did we **exclude** `submission/README.md`, `wip/`, `starter/`, and stub CSVs from the ZIP?
- [ ] Are the 12 files directly inside `Sprint3_Project_TeamName.zip` with exact spelling and lowercase names?
- [ ] Does `model.png` match every table, PK, and all 8 FKs in `warehouse.sql`?
