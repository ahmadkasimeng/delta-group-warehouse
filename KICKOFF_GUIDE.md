# Kickoff Guide — What Each Role Does (Self-Explanatory Playbook)

Use this file together with [`SCHEMA_CONTRACT.md`](./SCHEMA_CONTRACT.md) and [`RESPONSIBILITIES.md`](./RESPONSIBILITIES.md).
Everyone starts **at the same time** right after the 30-minute Wave 0 kickoff.

---

## Wave 0 — Quick Kickoff (30 min, All 6 Together)
1. Fill in names in [`RESPONSIBILITIES.md`](./RESPONSIBILITIES.md).
2. Review [`SCHEMA_CONTRACT.md`](./SCHEMA_CONTRACT.md) — make sure everyone agrees on every table, column, and key.
3. Everyone runs [`starter/sql/00_setup_raw.sql`](./starter/sql/00_setup_raw.sql) and [`starter/sql/01_check_project.sql`](./starter/sql/01_check_project.sql) in DBeaver.
4. **Role 1 immediately creates the 5 stub CSVs** in `wip/stub_csvs/` (10 min) so **Role 5 (Power BI)** starts building `report.pbix` without waiting for SQL!

---

## Role 1 — Data Modeler & Walkthrough Reporter

### Your Files
- **Create first (unblocks Role 5!):** 5 stub CSVs in `wip/stub_csvs/` — see [`wip/stub_csvs/README.md`](./wip/stub_csvs/README.md) for the exact headers and rules.
- **Wave 1:** `submission/model.drawio` and `submission/model.png`
- **Wave 3:** Screen recording (≤ 5 min) + [`submission/walkthrough.txt`](./submission/walkthrough.txt)

### Exact Checklist
- [ ] **First 10 minutes:** Create `dim_date.csv`, `dim_product.csv`, `dim_customer.csv` (include `current_region`), `fact_sales.csv`, and `fact_returns.csv` inside `wip/stub_csvs/` with 5–10 realistic sample rows matching `SCHEMA_CONTRACT.md`, then ping Role 5.
- [ ] Draw the star schema in draw.io with the 2 fact tables (`fact_sales`, `fact_returns`) and 3 shared dimensions (`dim_date`, `dim_customer` Type 2, `dim_product`).
- [ ] Show every **PK** and all **8 FKs** exactly as listed in `SCHEMA_CONTRACT.md`.
- [ ] Write the **grain of each fact table in one sentence** directly on the diagram.
- [ ] Mark all 3 date links clearly: `order_date_key` (**ACTIVE**), `ship_date_key` (**INACTIVE / dotted**), and `return_date_key` (**ACTIVE** — dates a return).
- [ ] Export diagram as `submission/model.png` and verify 1-to-1 match with `submission/warehouse.sql` in Wave 2.
- [ ] **Wave 3:** Record the ≤ 5-minute walkthrough video in this **exact order**:
  1. `model.png` + the grain of both facts.
  2. `warehouse.sql` running top-to-bottom on an empty schema + result of `SELECT * FROM delta_raw.check_project();`.
  3. The `KPI` page in Power BI with **January 2026** and **Delta** selected.
  4. `validation_sheet.csv` showing every row and difference.
  5. One real problem the team hit, how it was found, and how it was fixed (ask Role 6 for the best QA catch).
- [ ] Put the video link or filename in [`submission/walkthrough.txt`](./submission/walkthrough.txt).

---

## Role 2 — Warehouse SQL Engineer (Core Dimensions)

### Your Files
- **Wave 1:** [`wip/sql/01_dims.sql`](./wip/sql/01_dims.sql) *(merged into `submission/warehouse.sql` in Wave 2)*

### Exact Checklist
- [ ] Start `01_dims.sql` by dropping & recreating schema `delta_dw` (`DROP SCHEMA IF EXISTS delta_dw CASCADE; CREATE SCHEMA delta_dw;`).
- [ ] Build `delta_dw.dim_date` — **730 rows** from `2025-01-01` through `2026-12-31`, fiscal year starting Oct 1 named by end year (`2025-10-01` → `FY2026`), Fri & Sat as `is_weekend = TRUE`, integer `date_key` (`YYYYMMDD`), and `year_month` (`YYYY-MM`).
- [ ] Build `delta_dw.dim_product` — **4 rows** with surrogate PK `product_key`.
- [ ] Build `delta_dw.dim_customer` (SCD Type 2) from `delta_raw.crm_log`:
  - Deduplicate exact duplicate rows.
  - Ignore rows where **only `phone`** changed (only `city`, `region`, or `channel` changes start a new version).
  - Assign `customer_key = ROW_NUMBER() OVER (ORDER BY customer_id, valid_from)`.
  - Set `valid_to` to the day before the next version's `valid_from`, and `DATE '9999-12-31'` for the latest version; set `is_current` accordingly.
- [ ] **Self-checks before handoff:** `dim_date = 730`, `dim_product = 4`, `dim_customer = 26` versions across `20` distinct `customer_id`s, zero gaps or overlaps.
- [ ] Share the exact count of duplicate vs. phone-only rows you removed with Role 6 for `team_note.md`.

---

## Role 3 — Warehouse SQL Engineer (Core Facts, FKs & `kpi_slice`)

### Your Files
- **Wave 1:** [`wip/sql/02_facts_and_kpi.sql`](./wip/sql/02_facts_and_kpi.sql)
- **Wave 2:** Merge `01_dims.sql` + `02_facts_and_kpi.sql` → `submission/warehouse.sql` (with Role 2 & Role 6).

### Exact Checklist
- [ ] Write `delta_dw.fact_sales` against `SCHEMA_CONTRACT.md`:
  - One row per sales line from `delta_raw.sales_lines` (**1,099 rows**, `SUM(net_amount) = 59,408.01`).
  - Join to `dim_customer` on `customer_id` **AND** `order_date BETWEEN valid_from AND valid_to` (never on `customer_id` alone!).
  - Populate `order_date_key`, `ship_date_key` (`YYYYMMDD` integers), `customer_key`, `product_key`, `quantity`, `net_amount`, `cost_amount`.
  - Add composite PK `(sales_order_id, line_no)` and FKs #1–#4.
- [ ] Write `delta_dw.fact_returns` against `SCHEMA_CONTRACT.md`:
  - One row per returned line from `delta_raw.returns` (**97 rows**, `SUM(refund_amount) = 2,762.13`).
  - Get `customer_key` and `product_key` from the **original sale** in `fact_sales`; set `return_date_key` from `return_date`.
  - Add PK `return_id`, `UNIQUE (sales_order_id, line_no)`, and FKs #5–#8 (including FK #8 to `fact_sales(sales_order_id, line_no)`).
- [ ] Create view `delta_dw.kpi_slice` (`kpi`, `value` rounded to 2 decimals) for **January 2026** and **Region = `'Delta'`** (order-date region) with all 8 exact KPI names from `SCHEMA_CONTRACT.md`.
- [ ] **Self-checks after merging `warehouse.sql`:** Run `SELECT * FROM delta_raw.check_project();` → all 7 checks = `passed`, and verify all 8 `kpi_slice` numbers match page 5 of the brief.

---

## Role 4 — Advanced SQL Engineer (Tier 2 & Tier 3 — 30% of Scope Grade)

### Your Files
- **Wave 1:** [`wip/sql/tier2.sql`](./wip/sql/tier2.sql) and [`wip/sql/tier3.sql`](./wip/sql/tier3.sql)
- **Wave 2:** Copy verified files to `submission/tier2.sql` and `submission/tier3.sql`.

### Exact Checklist
- [ ] **Start immediately in Wave 1:** Inspect `delta_raw.crm_today`, `delta_raw.crm_late`, and `K-310`'s rows in `delta_raw.sales_lines` / `returns` / `crm_log`, and write both scripts against `SCHEMA_CONTRACT.md`.
- [ ] **`tier2.sql`** (runs after `warehouse.sql`):
  - (a) Add column `current_region TEXT` to `delta_dw.dim_customer` (use `ADD COLUMN IF NOT EXISTS` so it stays re-runnable!) and populate every customer's versions with their current version's `region`.
  - (b) Apply `delta_raw.crm_today` (close current version on `effective_date - 1`, insert new version with next `customer_key`). Must be **idempotent**: running `tier2.sql` twice in a row must not fail or change row counts (`28` versions).
  - (c) Refresh `current_region` after the load.
  - **Self-checks:** 28 versions; Jan 2026 Delta by `current_region` = `1,137.94`, by `region` = `1,207.24`, by `ship_date_key` = `1,417.50`.
- [ ] **`tier3.sql`** (runs after `tier2.sql`):
  - Apply `delta_raw.crm_late` (`K-310` moved to Coast on `2025-08-01`): split the version it falls in (`28` → `29` versions), preserve contiguous dates (`valid_from` / `valid_to`), refresh `current_region` if needed.
  - Re-key affected `fact_sales` rows (`43` lines of `K-310` worth `2,201.83` move from Delta to Coast).
  - Re-key `fact_returns` rows so every return keeps the `customer_key` of its original sale in `fact_sales`.
  - Create views `delta_dw.dim_customer_problems` (gaps/overlaps) and `delta_dw.fact_orphans` (missing key or `order_date` outside version) — **both must return 0 rows**.

---

## Role 5 — Power BI Developer (Core Report + Tier 2 Visuals)

### Your Files
- **Wave 1–2:** `submission/report.pbix` and `submission/kpi_page.png`

### Exact Checklist
- [ ] **Start immediately in Wave 1** as soon as Role 1 drops the 5 files in `wip/stub_csvs/`.
- [ ] Load all 5 CSVs into Power BI and verify `full_date`, `valid_from`, and `valid_to` are typed as **Date**.
- [ ] Model view: build the **7 relationships** listed in `SCHEMA_CONTRACT.md` (`order_date_key` ACTIVE, `ship_date_key` INACTIVE dotted, `return_date_key` ACTIVE) and mark `dim_date` as the **Date Table** on `full_date`.
- [ ] Create all **11 DAX measures inside table `fact_sales`**:
  - Core (10): `Net Sales`, `Total Cost`, `Orders`, `Average Order Value`, `Gross Margin %`, `Net Sales LY`, `Net Sales FYTD` (fiscal year ends `9/30`), `Refunds`, `Return Rate %`, `Customers` (`DISTINCTCOUNT(dim_customer[customer_id])` — NEVER `customer_key`!).
  - Tier 2 (+1): `Net Sales by Ship Date` (`USERELATIONSHIP`).
- [ ] Build one page named **`KPI`**:
  - 8 KPI cards (`Net Sales`, `Orders`, `Average Order Value`, `Net Sales LY`, `Gross Margin %`, `Refunds`, `Return Rate %`, `Net Sales FYTD`).
  - Line chart: `Net Sales` and `Net Sales LY` by `dim_date[year_month]`.
  - 2 slicers from dimensions: `dim_date[year_month]` and `dim_customer[region]`.
  - Tier 2 matrix: `Net Sales` by `dim_customer[region]` (as it was) next to `dim_customer[current_region]` (as it is).
- [ ] **Wave 2 (5-min refresh):** Point data sources to `wip/real_csvs/` (exported by Role 6 after `tier2.sql`), click **Refresh**, verify Q1 2026 `Customers = 20` and Jan 2026 Delta numbers, select **January 2026** + **Delta**, and export `submission/kpi_page.png`.

---

## Role 6 — Team Lead, QA Validator & Design Notes (Ahmed)

### Your Files
- **Wave 0:** [`RESPONSIBILITIES.md`](./RESPONSIBILITIES.md), [`SCHEMA_CONTRACT.md`](./SCHEMA_CONTRACT.md)
- **Wave 1:** [`wip/qa/verify_all.sql`](./wip/qa/verify_all.sql), [`wip/notes/data_profiling_notes.md`](./wip/notes/data_profiling_notes.md), [`submission/design_note.md`](./submission/design_note.md)
- **Wave 2–3:** `wip/real_csvs/*` (DBeaver exports), [`submission/validation_sheet.csv`](./submission/validation_sheet.csv), [`submission/team_note.md`](./submission/team_note.md), [`submission/contribution_log.md`](./submission/contribution_log.md), final ZIP upload.

### Exact Checklist
- [ ] **Wave 1 (parallel):** Profile `delta_raw` in [`wip/notes/data_profiling_notes.md`](./wip/notes/data_profiling_notes.md) to collect concrete facts for the 30% Quality rubric ("decisions justified with facts from the data").
- [ ] **Wave 1 (parallel):** Complete [`wip/qa/verify_all.sql`](./wip/qa/verify_all.sql) covering every Core, Tier 2, and Tier 3 self-check on page 5 of the brief.
- [ ] **Wave 1 (parallel):** Draft [`submission/design_note.md`](./submission/design_note.md) (3 sentences explaining why `Refunds` isn't subtracted inside `Net Sales` and why `Customers` must not count the surrogate key).
- [ ] **Wave 2 (Clean-room empty-DB test):** Run in exact order:
  1. `00_setup_raw.sql` → `01_check_project.sql` → `submission/warehouse.sql` → `check_project()` + Core checks.
  2. `submission/tier2.sql` → Tier 2 checks → **run `tier2.sql` a 2nd time** (confirm zero changes).
  3. **Export the 5 real CSVs from DBeaver into `wip/real_csvs/` right here** (before `tier3.sql`!) and notify Role 5.
  4. `submission/tier3.sql` → Tier 3 checks (`29` versions, `43` lines / `2,201.83`, both views = `0` rows).
- [ ] **Wave 2:** Populate [`submission/validation_sheet.csv`](./submission/validation_sheet.csv) comparing `kpi_slice` vs. Power BI (`difference = 0.00` for all 8 KPIs); audit `model.png` vs. `warehouse.sql`.
- [ ] **Wave 3:** Finalize `team_note.md` and `contribution_log.md`, review the ≤5-min walkthrough video, verify all 12 filenames in [`submission/README.md`](./submission/README.md), zip into `Sprint3_Project_TeamName.zip`, and upload on the LMS before Sunday 11:59 PM (Cairo).
