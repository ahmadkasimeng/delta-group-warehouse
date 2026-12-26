# Team Responsibilities & Live Progress Tracker

> **How we work (Dynamic Assignment):**
> - **Claim open tasks dynamically:** Put your name next to any open track below (and commit or ping the group) so nobody duplicates work.
> - **Everyone writes part of the build:** Make sure every one of the 6 team members owns at least one concrete technical/build deliverable and adds a daily line to [`submission/contribution_log.md`](./submission/contribution_log.md).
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
| **3** | **Warehouse SQL — Core Facts & KPIs** | `[Open — claim me!]` | Append `fact_sales` (1,099 rows incl. `unit_price`, `discount_pct`), `fact_returns` (97 rows), all 8 FKs, and `kpi_slice` view onto `submission/warehouse.sql` | `wip/sql/02_facts_and_kpi.sql` → `submission/warehouse.sql` | `[ ] Open (ready — dims are live!)` |
| **4** | **Warehouse SQL — Tier 2 & Tier 3** | `[Open — claim me!]` | `current_region`, idempotent `daily_load` (`crm_today`), `crm_late` split + re-keying, integrity views (`dim_customer_problems`, `fact_orphans`) | `wip/sql/tier2.sql`, `wip/sql/tier3.sql` → `submission/tier2.sql`, `submission/tier3.sql` | `[ ] Open (`tier2.sql` testable now!)` |
| **5** | **Power BI Developer (Core + Tier 2)** | `[Open — claim me!]` | `report.pbix` (7 relationships, Date table, 11 DAX measures, `KPI` page + Tier 2 matrix) + `kpi_page.png` | `wip/stub_csvs/*` (optional), `submission/report.pbix`, `submission/kpi_page.png` | `[ ] Open` |
| **6** | **Team Lead, QA Validator & Design Notes** | **Ahmed** | Repo & Schema Contract, branch reviews & merges, `delta_raw` profiling, empty-DB QA run, DBeaver CSV exports, `validation_sheet.csv`, `design_note.md`, `team_note.md`, `contribution_log.md`, final ZIP upload | `wip/qa/verify_all.sql`, `wip/notes/data_profiling_notes.md`, `wip/real_csvs/*`, `submission/validation_sheet.csv`, `submission/design_note.md`, `submission/team_note.md`, `submission/contribution_log.md` | `[~] In progress` |

---

## Handoff Checkpoints (Dependencies)

| Checkpoint | From → To | What gets handed off | Done? |
|---|---|---|---|
| **H0 (Model & Dims)** | Hager & Ahmed → Team | Polished `submission/model.drawio` + `model.png`, updated `SCHEMA_CONTRACT.md`, and live 3 dimensions in `submission/warehouse.sql` | `[x]` |
| **H1 (Optional Unblock)** | Any member → Track 5 | 5 stub CSVs in `wip/stub_csvs/` (or export the 3 live dims + mock 2 facts) if Power BI starts before Track 3 finishes | `[ ]` |
| **H2 (Core + Tiers SQL)** | Track 3 & Track 4 → Track 6 | Complete `submission/warehouse.sql`, `submission/tier2.sql`, `submission/tier3.sql` for clean empty-DB QA | `[ ]` |
| **H3 (Real CSV Export)** | Track 6 → Track 5 | 5 real CSVs in `wip/real_csvs/` (exported **after `tier2.sql`, before `tier3.sql`**) | `[ ]` |
| **H4 (Power BI Refresh)** | Track 5 → Track 6 | Refreshed `submission/report.pbix` + `submission/kpi_page.png` for `validation_sheet.csv` sign-off | `[ ]` |
| **H5 (Walkthrough)** | Track 6 → Track 1B | Approved final files + "1 bug found & fixed" story (e.g., Cairo DST 729-vs-730 fix) for the ≤5-min video | `[ ]` |

---

## Extra Contributions / Stretch Help Log
*(Log any cross-track reviews, debugging, pairing, or extra work here so it's credited in `submission/contribution_log.md` and `submission/team_note.md`.)*

| Date | Member | Helped With | Files / Notes |
|---|---|---|---|
| 2026-12-26 | Ahmed | Refactored `model.drawio` into zero-crossing planar layout incorporating Hager's full schema (`quarter`, `fiscal_year INT`, `fiscal_month INT`, `unit_price`, `discount_pct`, `M`/`NA`/`DD` badges) & synced `SCHEMA_CONTRACT.md` | `submission/model.drawio`, `submission/model.png`, `SCHEMA_CONTRACT.md` |
