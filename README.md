<p align="center">
  <img src="assets/raya_sprints_banner.png" alt="Sprints x Raya Information Technology x RTU" width="760">
</p>

<h1 align="center">Delta Group Data Warehouse &amp; Reconciled KPI Dashboard</h1>

<p align="center">
  <strong>End-to-end Kimball Galaxy Schema in PostgreSQL (SCD Type 2, Idempotent Daily Load, Late-Arriving Changes) + Power BI KPI Report with 0.00 SQL-to-BI Variance</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/PostgreSQL-16%2F19-336791?style=flat-square&logo=postgresql&logoColor=white" alt="PostgreSQL">
  <img src="https://img.shields.io/badge/Power%20BI-DAX%20%26%20Star%20Model-F2C811?style=flat-square&logo=powerbi&logoColor=black" alt="Power BI">
  <img src="https://img.shields.io/badge/Schema-Kimball%20Galaxy%20%2B%20SCD2-0F766E?style=flat-square" alt="Kimball Galaxy">
  <img src="https://img.shields.io/badge/SQL%20%E2%86%94%20BI%20Variance-0.00%20(8%2F8%20KPIs)-16A34A?style=flat-square" alt="0.00 Variance">
  <img src="https://img.shields.io/badge/Track-Raya%20IT%20%C3%97%20Sprints-1D4ED8?style=flat-square" alt="Raya x Sprints">
</p>

<p align="center">
  <a href="https://github.com/ahmadkasimeng/delta-group-warehouse/releases/tag/v1.0.0">Download Release v1.0.0</a> •
  <a href="https://drive.google.com/file/d/1Vm9qG8IJCmVy9L0Ci7EpTYxYB-ubMUvd/view">Watch 4.5-Min Walkthrough</a> •
  <a href="./SCHEMA_CONTRACT.md">Schema Contract</a> •
  <a href="./architecture_notes/README.md">Architecture Notes</a>
</p>

---

## Business Problem

Delta Group sells online and by phone across four Egyptian regions (**Greater Cairo**, **Coast**, **Delta**, and **Upper Egypt**). Sales leadership had two recurring complaints:
1. **Historical revenue kept shifting** every time a customer moved to another region (classic SCD Type 1 overwrite problem).
2. **Nobody could quantify refunds accurately** alongside sales, because 50 of 97 returns (51.5%) occur in a later calendar month than the original order.

**Our solution:** One PostgreSQL data warehouse (`delta_dw`) that preserves full customer history (SCD Type 2 + hybrid `current_region`), conforms both sales and returns onto shared dimensions, handles re-runnable daily loads and late-arriving changes, and feeds a Power BI KPI page where **every single KPI is reconciled to `0.00` difference against SQL**.

---

## Final Power BI KPI Dashboard

*Filtered to **January 2026** and **Region = Delta** — displaying all 8 core KPIs at exact 2-decimal precision, `Customers` (distinct `customer_id`), Tier 2 `Net Sales by Ship Date` (`USERELATIONSHIP`), and the Tier 2 **As-It-Was vs. As-It-Is-Today** regional matrix.*

<p align="center">
  <img src="submission/kpi_page.png" alt="Delta Group Power BI KPI Dashboard" width="960">
</p>

---

## Dimensional Model — Galaxy Schema (`delta_dw`)

Two fact tables (**`fact_sales`**, **`fact_returns`**) sharing three conformed dimensions (**`dim_date`**, **`dim_product`**, **`dim_customer` SCD Type 2**), designed upfront in [`SCHEMA_CONTRACT.md`](./SCHEMA_CONTRACT.md) so the entire team could build in parallel.

<p align="center">
  <img src="submission/model.png" alt="Delta Group Galaxy Schema" width="960">
</p>

---

## Reconciled Metrics (January 2026 — Delta)

All 8 core KPIs were independently verified between `delta_dw.kpi_slice` (PostgreSQL) and `submission/report.pbix` (Power BI):

| KPI | PostgreSQL (`kpi_slice`) | Power BI (`KPI` page) | Difference |
|---|---:|---:|---:|
| **Net Sales** | `1,207.24` | `1,207.24` | **`0.00`** |
| **Orders** | `13` | `13` | **`0.00`** |
| **Average Order Value** | `92.86` | `92.86` | **`0.00`** |
| **Net Sales LY** | `757.29` | `757.29` | **`0.00`** |
| **Gross Margin %** | `38.34%` | `38.34%` | **`0.00`** |
| **Refunds** | `120.13` | `120.13` | **`0.00`** |
| **Return Rate %** | `9.95%` | `9.95%` | **`0.00`** |
| **Net Sales FYTD** *(Oct 2025 – Jan 2026)* | `5,832.00` | `5,832.00` | **`0.00`** |

**Additional Verified Self-Checks:**
- **Core Row Counts:** `dim_date = 730`, `dim_product = 4`, `dim_customer = 26` versions (20 customers), `fact_sales = 1,099` (`59,408.01`), `fact_returns = 97` (`2,762.13`), `8` foreign keys (`delta_raw.check_project()` = **7/7 passed**).
- **Q1 2026 Customer Count:** `20` by `customer_id` (not `21` by surrogate `customer_key`).
- **Tier 2 (`tier2.sql`):** `28` versions (idempotent — `0` rows modified on re-run); Jan 2026 Delta *As It Is Today* = **`1,137.94`** vs. *As It Was* = **`1,207.24`**; *By Ship Date* = **`1,417.50`**.
- **Tier 3 (`tier3.sql`):** `29` versions after splitting late-arriving `K-310` (`2025-08-01`); `43` sales lines (`2,201.83`) + `2` returns (`16.51`) re-keyed to Coast; `dim_customer_problems = 0` rows, `fact_orphans = 0` rows.

---

## Engineering Highlights & Real Bugs We Caught

1. **The `Africa/Cairo` Midnight DST Bug (`729` vs. `730` rows):** Using `generate_series(DATE '2025-01-01', DATE '2026-12-31', INTERVAL '1 day')` on a PostgreSQL server in `Africa/Cairo` shifted timestamps to `01:00` on spring-forward midnight (`2025-04-25`), silently dropping `2026-12-31`. Fixed permanently with timezone-free integer addition: `DATE '2025-01-01' + generate_series(0, 729)`.
2. **8 SQL Foreign Keys vs. 7 Power BI Relationships:** PostgreSQL enforces composite FK #8 `fact_returns(sales_order_id, line_no) → fact_sales(sales_order_id, line_no)` with `UNIQUE` (`1 : 0..1`) for referential integrity and deterministic Tier 3 re-keying, while Power BI intentionally keeps only the 7 conformed dimension links to avoid ambiguous filter paths across `dim_date`.
3. **Stale `current_region` Caught by Automated QA (`tier3.sql`):** Our regression suite (`wip/qa/verify_all.sql`) caught that splitting `K-310`'s late-arriving move to `Coast` initially left `current_region = 'Delta'` stale on `K-310`'s rows; adding a post-split refresh and hardening `fact_orphans` with `LEFT JOIN` eliminated the gap.
4. **Parallel Collaboration via Git & Contract-First Design:** Freezing [`SCHEMA_CONTRACT.md`](./SCHEMA_CONTRACT.md) upfront allowed dimensions, facts, Tier 2/3 SQL, Power BI, and QA to run on separate branches (`hager/model-and-dimensions`, `feat/warehouse-facts-kpi-tiers`, `fix/tier3-current-region-and-qa`, `fix/powerbi-kpi-tier2`) with Pull Request reviews before merging to `main`.

> Want the deeper rationale behind each modeling choice? Browse all 10 short write-ups in [**`architecture_notes/`**](./architecture_notes/README.md).

---

## Run It Yourself in 60 Seconds

### Prerequisites
- PostgreSQL 16+ (`psql` or DBeaver)
- Power BI Desktop *(optional — to inspect `submission/report.pbix`)*

### Quickstart (`psql`)
Create an empty database (e.g., `delta_group`) and run the layered SQL pipeline top-to-bottom:

```bash
# 1. Load raw tables & starter check function (schema: delta_raw)
psql -U postgres -d delta_group -v ON_ERROR_STOP=1 -f starter/sql/00_setup_raw.sql
psql -U postgres -d delta_group -v ON_ERROR_STOP=1 -f starter/sql/01_check_project.sql

# 2. Build Core warehouse (schema: delta_dw) & verify 7/7 checks + 8 KPIs
psql -U postgres -d delta_group -v ON_ERROR_STOP=1 -f submission/warehouse.sql
psql -U postgres -d delta_group -c "SELECT * FROM delta_raw.check_project();"
psql -U postgres -d delta_group -c "SELECT * FROM delta_dw.kpi_slice ORDER BY kpi;"

# 3. Run Tier 2 twice (proves idempotency -> 28 versions, 0 changes on 2nd run)
psql -U postgres -d delta_group -v ON_ERROR_STOP=1 -f submission/tier2.sql
psql -U postgres -d delta_group -v ON_ERROR_STOP=1 -f submission/tier2.sql

# 4. Run Tier 3 (late-arriving K-310 split -> 29 versions, 0 problems, 0 orphans)
psql -U postgres -d delta_group -v ON_ERROR_STOP=1 -f submission/tier3.sql
psql -U postgres -d delta_group -c "SELECT count(*) AS customer_problems FROM delta_dw.dim_customer_problems; SELECT count(*) AS fact_orphans FROM delta_dw.fact_orphans;"
```

Or run the full automated `PASS`/`FAIL` verification suite in [`wip/qa/verify_all.sql`](./wip/qa/verify_all.sql) (Sections A, B, and C).

---

## Repository Structure

```text
delta-group-warehouse/
├── README.md                  # Project showcase, architecture visuals & 60-sec quickstart
├── SCHEMA_CONTRACT.md         # Frozen table, column, key & Power BI contract
├── architecture_notes/        # 10 short dimensional modeling & SQL engineering notes
├── starter/                   # Raw SQL setup (00_setup_raw.sql, 01_check_project.sql) & raw CSVs
├── submission/                # Final verified deliverables (model, warehouse/tier2/tier3 SQL, PBIX, validation)
└── wip/                       # Automated QA suite (verify_all.sql), post-Tier 2 CSV exports & team notes
```

---

## Team 4 & Acknowledgments

Built as our Sprint 03 team project in the **[Raya Information Technology](https://www.linkedin.com/company/raya-integration/)** × **[Sprints](https://www.linkedin.com/company/sprintsai/)** Data & BI Track.

| Member | Role & Key Contributions | Profile |
|---|---|---|
| **Ahmed Ibrahim Kasim** | **Team Lead & Technical QA** — Repo & `SCHEMA_CONTRACT.md`, parallel Git workflow & PR reviews, zero-crossing galaxy diagram polish, Tier 3 `K-310` fix & `verify_all.sql`, live Postgres QA, CSV exports & release packaging | [GitHub](https://github.com/ahmadkasimeng) |
| **Hager Osama El-Sayed** | **Data Modeler & Core Dimensions SQL** — Galaxy schema design, `dim_date` (catching & fixing the `Africa/Cairo` DST 729-row bug), `dim_product`, and `dim_customer` (SCD Type 2) | [LinkedIn](https://www.linkedin.com/in/hager-osama-b43956344/) |
| **Abdullah Mahrous** | **Core Facts & Tiers SQL** — `fact_sales`, `fact_returns`, 8 foreign keys, `kpi_slice`, idempotent `tier2.sql` daily load, and `tier3.sql` late-arriving split + integrity views | [LinkedIn](https://www.linkedin.com/in/abdullah-mahrous-14b9111b9/) |
| **Abanoub Emad Attia** | **Power BI Developer** — Semantic model (7 star relationships, Date table), 11 DAX measures (incl. `USERELATIONSHIP` Ship Date), executive `KPI` dashboard & Tier 2 matrix | [LinkedIn](https://www.linkedin.com/in/abanoub-emad-attia/) |
| **Abdullah Ghiath Kossay Elkhateeb** | **Walkthrough Reporter** — Prepared and recorded the 4.5-minute live walkthrough covering the galaxy model, empty-DB execution, `check_project()`, `kpi_slice`, KPI page, validation sheet & Cairo DST fix | — |
| **Ahmed Ibrahim Ali Osman** | **Final QA & Documentation Review** — Independent rubric review across `validation_sheet.csv`, `design_note.md`, `team_note.md`, and final 12-file submission check | [LinkedIn](https://www.linkedin.com/in/ahmed-ibrahim1752/) |

**Special thanks** to our Coach **[Ahmed Arnos](https://www.linkedin.com/in/ahmed-arnos/)** and Instructor **[Fakhruldeen](https://www.linkedin.com/in/fakhruldeen/)** for their guidance, structured labs, and feedback throughout the sprint.
