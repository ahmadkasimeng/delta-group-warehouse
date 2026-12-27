# 5-Minute Walkthrough Recording Script (Target: ~4 min 20 sec)

> **Brief rules:** Max **5 minutes**, screen recording only (faces not needed), plain speaking (not a performance), shown in this **EXACT 5-step order**.
>
> **Pre-recording setup (open these 4 tabs/windows before hitting Record):**
> 1. `submission/model.png` (zoomed clearly to fit screen)
> 2. DBeaver connected to `delta_group` with `submission/warehouse.sql` open (make sure `delta_raw` is already loaded from `00_setup_raw.sql` & `01_check_project.sql`) and a separate query tab ready with `SELECT * FROM delta_raw.check_project();` + `SELECT * FROM delta_dw.kpi_slice;`
> 3. Power BI Desktop open on `submission/report.pbix` → `KPI` page with **January 2026** and **Delta** selected
> 4. `submission/validation_sheet.csv` open in Excel or VS Code

---

## Step 1 — Model & Both Fact Grains (`0:00 – 0:50`)
*Show `submission/model.png` on screen.*

- "Hi, this is Team **[TEAM NAME]**'s Sprint 3 project for Delta Group."
- "Here is our galaxy schema in `delta_dw`: **two fact tables**—`fact_sales` and `fact_returns`—sharing **three conformed dimensions**: `dim_date`, `dim_product`, and `dim_customer` as SCD Type 2."
- "**Grain of `fact_sales`:** one row per sales order line (`sales_order_id`, `line_no`) — 1,099 lines across 540 orders."
- "**Grain of `fact_returns`:** one row per returned sales line (`return_id`), with at most one return per sales line — 97 rows."
- "On `fact_sales`, `order_date_key` is the **active** relationship to `dim_date` and `ship_date_key` is **inactive** (dotted, activated via `USERELATIONSHIP`). A return is dated by **`return_date_key`** (active), while keeping the `customer_key` of its original sale—because 50 of the 97 returns fall in a later month than the original order."
- "All **8 foreign keys** match `warehouse.sql` 1-to-1, including composite FK #8 from `fact_returns` to `fact_sales` for SQL referential integrity."

---

## Step 2 — Empty-Schema Run & `check_project()` (`0:50 – 1:55`)
*Switch to DBeaver.*

- "Now I'll run `submission/warehouse.sql` top-to-bottom on a clean `delta_dw` schema *(press Alt+X — starts with `DROP SCHEMA IF EXISTS delta_dw CASCADE; CREATE SCHEMA delta_dw;`)*."
- "It finishes cleanly with zero errors: 730 days in `dim_date` (fiscal year starting October 1, Friday/Saturday weekend), 4 products in `dim_product`, 26 SCD Type 2 customer versions across 20 customers in `dim_customer`, 1,099 rows in `fact_sales`, 97 rows in `fact_returns`, and the `kpi_slice` view."
- "Now let's run `SELECT * FROM delta_raw.check_project();` *(run it)* — **all 7 checks say `passed`**, including all 8 foreign keys and `kpi_slice`."
- *(Optional 10-second bonus if moving smoothly: "We also completed and verified `tier2.sql`—idempotent on re-run with 28 versions—and `tier3.sql`—29 versions, 43 `K-310` lines moved to Coast, and 0 rows in both `dim_customer_problems` and `fact_orphans`.")*

---

## Step 3 — Power BI `KPI` Page (`1:55 – 2:55`)
*Switch to Power BI Desktop (`submission/report.pbix`, page `KPI`).*

- "Here is our Power BI `KPI` page built from the post-Tier 2 CSV exports, filtered to **January 2026** and **Region = Delta**."
- "All 8 core KPIs appear at 2 decimal places: Net Sales `1,207.24`, Net Sales LY `757.29`, Orders `13`, Average Order Value `92.86`, Gross Margin `38.34%`, Net Sales FYTD `5,832.00`, Refunds `120.13`, and Return Rate `9.95%`."
- "Below is the Net Sales vs. Net Sales LY trend line by `year_month` (kept visible across all months while the slicer filters the cards), plus our Tier 2 additions: **Net Sales by Ship Date** (`1,417.50` using `USERELATIONSHIP`) and the **Region As It Was vs. Current Region As It Is** matrix showing Delta dropping from `1,207.24` to `1,137.94` because `K-305` moved from Delta to Upper Egypt in February 2026 (`$69.30`)."

---

## Step 4 — Validation Sheet (`2:55 – 3:35`)
*Switch to `submission/validation_sheet.csv`.*

- "Here is `validation_sheet.csv` comparing every single one of the 8 KPIs from `delta_dw.kpi_slice` against Power BI for January 2026 Delta."
- "Every row matches to two decimal places with a **`0.00` difference** across all 8 KPIs."

---

## Step 5 — One Problem We Met, Found & Fixed (`3:35 – 4:25`)
*Pick ONE of these two real stories (both are awesome—Story A is shortest and super clear!):*

- **Story A (Cairo DST 729-Row Bug — super crisp!):**
  - "**Problem:** When we first built `dim_date` using PostgreSQL's `generate_series(DATE '2025-01-01', DATE '2026-12-31', INTERVAL '1 day')` on our `Africa/Cairo` server, it only generated **729 rows** instead of 730."
  - "**How we found it:** `check_project()` flagged `dim_date has 730 rows` as `'not done yet'`, and inspecting `MAX(full_date)` showed `2026-12-30`. Because Egypt's daylight saving jumps at midnight (`00:00 → 01:00`), PostgreSQL's `timestamptz` series shifted to `01:00` and dropped `2026-12-31`."
  - "**How we fixed it:** We replaced the interval series with timezone-free integer addition (`DATE '2025-01-01' + generate_series(0, 729)`), which reliably produces 730 rows everywhere."
- **Story B (Alternative — Tier 3 QA Bug):**
  - "**Problem:** During our QA review of `tier3.sql`, after splitting `K-310`'s late-arriving move to `Coast`, `K-310`'s `current_region` stayed stale as `'Delta'` on both versions."
  - "**How we found it:** Our automated `verify_all.sql` regression check compared every row's `current_region` against the customer's `is_current = TRUE` row."
  - "**How we fixed it:** We added a post-split `current_region` refresh `UPDATE` in `tier3.sql` and hardened `fact_orphans` with `LEFT JOIN`, bringing stale rows and orphans to `0`."

- "That completes our walkthrough—thank you!" *(Stop recording — verify duration is under 5:00, upload with "Anyone with link can view", and paste link into `submission/walkthrough.txt`!)*
