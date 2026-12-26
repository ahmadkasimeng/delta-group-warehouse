# Final Submission Checklist (Do NOT Include This README in the ZIP!)

Before zipping into **`Sprint3_Project_TeamName.zip`** and uploading on the LMS (**Sunday 27 December 2026, 11:59 PM Cairo**), verify every single item below:

## Exact Files to Include in `Sprint3_Project_TeamName.zip` (12 Files)

### Core (9 files — 60% Scope)
- [x] `model.drawio` *(merged to `main` — re-verify after facts are appended)*
- [x] `model.png` *(merged to `main` — re-verify after facts are appended)*
- [ ] `warehouse.sql` *(runs top-to-bottom from an empty DB after `00_setup_raw.sql`; all 7 checks in `delta_raw.check_project()` = `passed`)*
- [ ] `report.pbix` *(refreshed on `wip/real_csvs/` exported after `tier2.sql` and before `tier3.sql`)*
- [ ] `kpi_page.png` *(page named `KPI`, filtered to **January 2026** and **Delta**)*
- [ ] `validation_sheet.csv` *(all 8 KPIs filled; `difference = 0.00` or explained in 1 sentence)*
- [ ] `walkthrough.txt` *(link or filename of ≤5-min recording following the 5 ordered steps)*
- [ ] `team_note.md` *(team name, all 6 members' roles/work, 3 proudest decisions backed by data facts)*
- [ ] `contribution_log.md` *(1 line per person per day for all 6 members)*

### Higher Tiers (3 files — 30% Scope)
- [ ] `tier2.sql` *(runs cleanly after `warehouse.sql`; running twice changes nothing; 28 versions)*
- [ ] `tier3.sql` *(runs cleanly after `tier2.sql`; 29 versions; 43 lines / `2,201.83` moved; both integrity views return 0 rows)*
- [ ] `design_note.md` *(3 clean sentences; remove the HTML comment block before zipping)*

## Final Sanity Checks
- [ ] Did we **exclude** `submission/README.md`, `wip/`, `starter/`, and stub CSVs from the ZIP?
- [ ] Are the 12 files directly inside `Sprint3_Project_TeamName.zip` with exact spelling and lowercase names?
- [ ] Does `model.png` match every table, PK, and all 8 FKs in `warehouse.sql`?
