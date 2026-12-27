# Final Submission Checklist (Do NOT Include This README in the ZIP!)

Before zipping into **`Sprint3_Project_Team4.zip`** and uploading on the LMS (**Sunday 27 December 2026, 11:59 PM Cairo**), verify every single item below:

## Exact Files Included in `Sprint3_Project_Team4.zip` (12 Files)

### Core (9 files — 60% Scope)
- [x] `model.drawio` *(merged to `main` — verified 1-to-1 parity with `warehouse.sql`)*
- [x] `model.png` *(merged to `main` — verified 1-to-1 parity with `warehouse.sql`)*
- [x] `warehouse.sql` *(verified live on Postgres 19 / `Africa/Cairo`: 7/7 `check_project()` passed, 8/8 `kpi_slice` PASS, Q1 2026 20/21 PASS)*
- [x] `report.pbix` *(PR #4 merged — all 10 KPI/bonus cards, line chart, slicers, Tier 2 matrix & `USERELATIONSHIP` Ship Date verified)*
- [x] `kpi_page.png` *(PR #4 merged — exact 2-decimal Core + Tier 2 numbers on one page)*
- [x] `validation_sheet.csv` *(all 8 KPIs reconciled against live `kpi_slice` and `kpi_page.png` — `0.00` diff on all 8 rows)*
- [x] `walkthrough.txt` *(links to verified 4m 27s video covering all 5 required steps in order)*
- [x] `team_note.md` *(Team 4, all 6 members' clear roles, 3 data-backed decisions, zero placeholders)*
- [x] `contribution_log.md` *(all 6 members logged cleanly through 2026-12-27, zero placeholders)*

### Higher Tiers (3 files — 30% Scope)
- [x] `tier2.sql` *(verified live on Postgres 19: 5/5 PASS on Run #1 & Run #2 — 0 rows changed on 2nd run, 28 versions)*
- [x] `tier3.sql` *(verified live on Postgres 19: 7/7 PASS on Run #1 & Run #2 — 29 versions, 43 lines / `2,201.83`, 2 returns, `K-310` `current_region = 'Coast'`, 0 problems/orphans)*
- [x] `design_note.md` *(exact 3 data-backed sentences covering `Refunds` vs. `Net Sales` & `customer_id` vs. `customer_key`)*

## Final Sanity Checks
- [x] Excluded `submission/README.md`, `wip/`, `starter/`, and study notes from the ZIP.
- [x] Verified all 12 files sit directly at the root of `Sprint3_Project_Team4.zip` with exact lowercase filenames.
- [x] Verified `model.png` matches every table, PK, and all 8 FKs in `warehouse.sql`.
