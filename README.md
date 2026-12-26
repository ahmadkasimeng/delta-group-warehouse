# Sprint 03 Project — Delta Group Data Warehouse & KPI Report

Welcome team! This repository is set up so all **6 members can work in parallel** with zero merge conflicts and zero waiting.

> **Current Status (Updated 26 Dec 2026 — Evening):**
> - **DONE & merged into `main`:** Galaxy diagram ([`submission/model.drawio`](./submission/model.drawio) + [`submission/model.png`](./submission/model.png)) and **ALL SQL** — Core Warehouse ([`submission/warehouse.sql`](./submission/warehouse.sql)), Tier 2 ([`submission/tier2.sql`](./submission/tier2.sql)), Tier 3 ([`submission/tier3.sql`](./submission/tier3.sql)), and QA script ([`wip/qa/verify_all.sql`](./wip/qa/verify_all.sql)).
> - **Next up (open to claim in [`RESPONSIBILITIES.md`](./RESPONSIBILITIES.md)):** Run live Postgres QA & export the 5 real CSVs (`wip/real_csvs/`), build **Power BI** (`report.pbix` + `kpi_page.png`), fill `validation_sheet.csv` / `design_note.md` / `team_note.md`, and record the ≤5-min **Walkthrough** video!

- **Deadline:** Sunday, **27 December 2026, 11:59 PM (Cairo)** *(aim to freeze files by 9:00 PM)*
- **Submission archive:** `Sprint3_Project_TeamName.zip` (uploaded by the Team Lead on the LMS)
- **Tools:** PostgreSQL 16 + DBeaver, Power BI Desktop (Windows), draw.io, text editor / Excel

---

## Start Here (5-Minute Setup for Everyone)

1. **Read your base role** in [`RESPONSIBILITIES.md`](./RESPONSIBILITIES.md) (names filled in by the Team Lead).
2. **Read the frozen table & column names** in [`SCHEMA_CONTRACT.md`](./SCHEMA_CONTRACT.md) — **never rename a contracted table, column, or key** without telling the whole team first.
3. **Follow your step-by-step checklist** in [`KICKOFF_GUIDE.md`](./KICKOFF_GUIDE.md).
4. **Run the starter SQL once in DBeaver** (Alt+X):
   - [`starter/sql/00_setup_raw.sql`](./starter/sql/00_setup_raw.sql) (creates `delta_raw`)
   - [`starter/sql/01_check_project.sql`](./starter/sql/01_check_project.sql) (creates `delta_raw.check_project()`)
5. **Log 1 line every day** in [`submission/contribution_log.md`](./submission/contribution_log.md) (or send it to the Team Lead at end of day).

---

## Repository Map

| Path | Purpose | Who edits it |
|---|---|---|
| [`SCHEMA_CONTRACT.md`](./SCHEMA_CONTRACT.md) | **Single source of truth** for all 5 tables, columns, types, 8 FKs, views, and Power BI measures | Frozen at kickoff (Team Lead approves changes) |
| [`RESPONSIBILITIES.md`](./RESPONSIBILITIES.md) | Team roster, initial base work per member, progress tracker, and stretch/extra help log | Team Lead & all members |
| [`KICKOFF_GUIDE.md`](./KICKOFF_GUIDE.md) | Self-explanatory instructions for each of the 6 roles across all waves | Reference for all members |
| `starter/` | Read-only copy of the raw SQL setup and raw CSV files | **Do not modify** |
| `wip/sql/` | Parallel SQL modules (`02_facts_and_kpi.sql`, `tier2.sql`, `tier3.sql`; `01_dims.sql` is already completed in `submission/warehouse.sql`) | SQL contributors |
| `wip/stub_csvs/` | 5 tiny mock CSVs created right after kickoff so Power BI starts immediately | Role 1 creates → Role 5 reads |
| `wip/real_csvs/` | Real DBeaver CSV exports (exported **after `tier2.sql` and before `tier3.sql`**) | Role 6 exports → Role 5 refreshes |
| `wip/qa/` & `wip/notes/` | Internal verification script (`verify_all.sql`) and raw-data profiling facts | Role 6 (QA & Leader) |
| `submission/` | **Final deliverables only** — zipped into `Sprint3_Project_TeamName.zip` (exclude `submission/README.md`) | Assembled in Wave 2–3 |

---

## Parallel Execution Waves

```
Wave 0 (Done)           : Schema Contract locked; galaxy model + 3 Core Dimensions merged into main.
Wave 1 (Done — SQL)     : Core Facts, 8 FKs, kpi_slice, Tier 2 & Tier 3 SQL built, reviewed, fixed, and merged into main.
Wave 2 (In Progress)    : Run clean empty-DB QA (wip/qa/verify_all.sql) -> export 5 real CSVs after tier2.sql ->
                          Power BI (report.pbix + kpi_page.png) -> reconcile validation_sheet.csv + design_note.md.
Wave 3 (Walkthrough/Zip): Record <=5 min walkthrough, finalize team_note.md & contribution_log.md, zip 12 files, submit.
```

---

## 3 Golden Rules (Don't Break These!)

1. **Follow `SCHEMA_CONTRACT.md` to the letter** — `model.png`, `warehouse.sql`, `tier2.sql`, `tier3.sql`, and `report.pbix` must all use the exact same table, column, and key names.
2. **Export Power BI CSVs *after* `warehouse.sql` + `tier2.sql`, and *before* `tier3.sql`** — this gives Power BI `current_region` for the Tier 2 matrix while keeping Core Jan 2026 Delta KPIs aligned with `kpi_slice` (`1,207.24`).
3. **Every person writes part of the build** and must be able to explain any part of the project.
