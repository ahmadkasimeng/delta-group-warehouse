# Schema Contract — `delta_dw` (Frozen Interface)

> **Purpose:** This contract locks all table names, column names, data types, keys, views, and Power BI measures so all 6 teammates can build `model.drawio`, `01_dims.sql`, `02_facts_and_kpi.sql`, `tier2.sql`, `tier3.sql`, `report.pbix`, and QA tests **in parallel**.
>
> **Rule:** If anyone thinks a column name or type needs to change, post in the team chat and get Team Lead sign-off **before** changing it.

---

## 1. Schema Name
- Raw schema (provided by `starter/sql/00_setup_raw.sql`): `delta_raw`
- Warehouse schema (built by `warehouse.sql`): **`delta_dw`**

---

## 2. The 5 Star-Schema Tables

### 2.1 `delta_dw.dim_date` (730 rows: `2025-01-01` to `2026-12-31`)
- Fiscal year starts **1 October** and is named by the ending year (e.g., October 2025 → `fiscal_year = 2026`, `fiscal_month = 1`).
- Weekend is **Friday and Saturday** (`EXTRACT(ISODOW FROM full_date) IN (5, 6)` in PostgreSQL).
- **DST Note (`Africa/Cairo`):** Generate dates with `DATE '2025-01-01' + generate_series(0, 729)` rather than a timestamp/interval series so DST midnight does not drop a day (729 rows).

| Column | PostgreSQL Type | Constraints / Example |
|---|---|---|
| `date_key` | `INT` | **PK** — YYYYMMDD integer, e.g., `20260115` |
| `full_date` | `DATE` | `NOT NULL UNIQUE` — e.g., `2026-01-15` *(Power BI Date Table column)* |
| `year` | `INT` | `NOT NULL` — e.g., `2026` |
| `quarter` | `INT` | `NOT NULL` — calendar quarter `1` to `4` |
| `month` | `INT` | `NOT NULL` — `1` to `12` |
| `month_name` | `TEXT` | `NOT NULL` — e.g., `'January'` |
| `year_month` | `TEXT` | `NOT NULL` — `'YYYY-MM'`, e.g., `'2026-01'` *(Power BI slicer & line chart axis)* |
| `day_name` | `TEXT` | `NOT NULL` — e.g., `'Thursday'` |
| `is_weekend` | `BOOLEAN` | `NOT NULL` — `TRUE` on Fri/Sat, `FALSE` Sun–Thu |
| `fiscal_year` | `INT` | `NOT NULL` — ending year integer, e.g., `2026` (Oct 2025 – Sep 2026) |
| `fiscal_month` | `INT` | `NOT NULL` — `1` (Oct) to `12` (Sep); Jan = `4` |

---

### 2.2 `delta_dw.dim_product` (4 rows)

| Column | PostgreSQL Type | Constraints / Example |
|---|---|---|
| `product_key` | `INTEGER` | **PK** — surrogate key (`ROW_NUMBER() OVER (ORDER BY product_code)`) |
| `product_code` | `TEXT` | `NOT NULL UNIQUE` — e.g., `'P-100'` |
| `product_name` | `TEXT` | `NOT NULL` — e.g., `'Water bottle'` |
| `category` | `TEXT` | `NOT NULL` — e.g., `'Home'` |
| `list_price` | `NUMERIC(10,2)` | `NOT NULL` — e.g., `12.50` |

---

### 2.3 `delta_dw.dim_customer` (SCD Type 2 — 26 rows Core, 28 Tier 2, 29 Tier 3)
- Built from `delta_raw.crm_log` (38 rows → 26 versions of 20 customers).
- **Version rule:** Only a change in `city`, `region`, or `channel` creates a new version. Exact duplicates and phone-only changes are noise and do **not** create new versions.
- `customer_key` = `ROW_NUMBER() OVER (ORDER BY customer_id, valid_from)`.

| Column | PostgreSQL Type | Constraints / Example |
|---|---|---|
| `customer_key` | `INTEGER` | **PK** — surrogate version key (`1..26` in Core) |
| `customer_id` | `TEXT` | `NOT NULL` — natural business key, e.g., `'K-301'` |
| `customer_name` | `TEXT` | `NOT NULL` — e.g., `'Noha Rashed'` |
| `city` | `TEXT` | `NOT NULL` — e.g., `'Tanta'` |
| `region` | `TEXT` | `NOT NULL` — region **as it was** during `[valid_from, valid_to]` |
| `channel` | `TEXT` | `NOT NULL` — `'Web'`, `'Phone'`, or `'App'` |
| `valid_from` | `DATE` | `NOT NULL` — version start date (inclusive); `UNIQUE (customer_id, valid_from)` |
| `valid_to` | `DATE` | `NOT NULL` — version end date (inclusive; `DATE '9999-12-31'` for current version) |
| `is_current` | `BOOLEAN` | `NOT NULL` — `TRUE` for current version, `FALSE` otherwise |
| `current_region` *(Tier 2)* | `TEXT` | **Added in `tier2.sql`** (NOT in `warehouse.sql`). Include in `wip/stub_csvs/dim_customer.csv` so Power BI can build the Tier 2 matrix immediately. |

---

### 2.4 `delta_dw.fact_sales` (1,099 rows; `SUM(net_amount) = 59408.01`)
- **Grain:** One row per sales order line (`sales_order_id`, `line_no`).
- **SCD Join Rule:** Match `dim_customer` where `s.customer_id = c.customer_id AND s.order_date BETWEEN c.valid_from AND c.valid_to`. Never join on `customer_id` alone.

| Column | PostgreSQL Type | Constraints / Notes |
|---|---|---|
| `sales_order_id` | `TEXT` | **PK (part 1)** — also used for `Orders = COUNT(DISTINCT sales_order_id)` |
| `line_no` | `INTEGER` | **PK (part 2)** — composite `PRIMARY KEY (sales_order_id, line_no)` |
| `order_date_key` | `INTEGER` | `NOT NULL`, **FK #1** → `dim_date(date_key)` *(Power BI: ACTIVE)* |
| `ship_date_key` | `INTEGER` | `NOT NULL`, **FK #2** → `dim_date(date_key)` *(Power BI: INACTIVE / dotted)* |
| `customer_key` | `INTEGER` | `NOT NULL`, **FK #3** → `dim_customer(customer_key)` (valid on `order_date`) |
| `product_key` | `INTEGER` | `NOT NULL`, **FK #4** → `dim_product(product_key)` |
| `quantity` | `INT` | `NOT NULL` — **Additive (`M`)** |
| `net_amount` | `NUMERIC(10,2)` | `NOT NULL` — **Additive (`M`)** |
| `cost_amount` | `NUMERIC(10,2)` | `NOT NULL` — **Additive (`M`)** |
| `unit_price` | `NUMERIC(10,2)` | `NOT NULL` — **Non-additive (`NA`)**: transaction price, never `SUM` |
| `discount_pct` | `INT` | `NOT NULL` — **Non-additive (`NA`)**: discount tier (`0`, `5`, `10`), never `SUM` |

---

### 2.5 `delta_dw.fact_returns` (97 rows; `SUM(refund_amount) = 2762.13`)
- **Grain:** One row per returned sales line (`return_id`; at most one return per sales line).
- **Date & Customer Rule:** Dated by `return_date` (`return_date_key`), while `customer_key` and `product_key` come from the **original sale** in `fact_sales`.

| Column | PostgreSQL Type | Constraints / Notes |
|---|---|---|
| `return_id` | `TEXT` | **PK** — e.g., `'RT-0001'` |
| `sales_order_id` | `TEXT` | `NOT NULL` — composite **FK #8** (part 1) & `UNIQUE (sales_order_id, line_no)` |
| `line_no` | `INTEGER` | `NOT NULL` — composite **FK #8** (part 2) |
| `return_date_key` | `INTEGER` | `NOT NULL`, **FK #5** → `dim_date(date_key)` *(Power BI: ACTIVE)* |
| `customer_key` | `INTEGER` | `NOT NULL`, **FK #6** → `dim_customer(customer_key)` (from original `fact_sales` row) |
| `product_key` | `INTEGER` | `NOT NULL`, **FK #7** → `dim_product(product_key)` |
| `return_qty` | `INTEGER` | `NOT NULL` |
| `refund_amount` | `NUMERIC(10,2)` | `NOT NULL` |
| `reason` | `TEXT` | **Degenerate attribute (`DD`)** — return reason (e.g., `'Damaged'`, `'Changed mind'`) |

---

## 3. All 8 Foreign Keys (Required by `check_project()`)

`delta_raw.check_project()` checks that `pg_constraint` has **exactly 8** foreign keys (`contype = 'f'`) in schema `delta_dw`:

| # | Table | Constraint Name | Columns | References |
|---|---|---|---|---|
| 1 | `fact_sales` | `fk_fact_sales_order_date` | `(order_date_key)` | `delta_dw.dim_date(date_key)` |
| 2 | `fact_sales` | `fk_fact_sales_ship_date` | `(ship_date_key)` | `delta_dw.dim_date(date_key)` |
| 3 | `fact_sales` | `fk_fact_sales_customer` | `(customer_key)` | `delta_dw.dim_customer(customer_key)` |
| 4 | `fact_sales` | `fk_fact_sales_product` | `(product_key)` | `delta_dw.dim_product(product_key)` |
| 5 | `fact_returns` | `fk_fact_returns_return_date` | `(return_date_key)` | `delta_dw.dim_date(date_key)` |
| 6 | `fact_returns` | `fk_fact_returns_customer` | `(customer_key)` | `delta_dw.dim_customer(customer_key)` |
| 7 | `fact_returns` | `fk_fact_returns_product` | `(product_key)` | `delta_dw.dim_product(product_key)` |
| 8 | `fact_returns` | `fk_fact_returns_sales_line` | `(sales_order_id, line_no)` | `delta_dw.fact_sales(sales_order_id, line_no)` |

> **Diagram check:** `model.drawio` / `model.png` must display these exact 5 tables, all PKs, and all 8 FKs.

---

## 4. Required SQL Views

### 4.1 Core View: `delta_dw.kpi_slice` (created in `warehouse.sql`)
- Slice: **January 2026** (`year_month = '2026-01'`) and **Region = `'Delta'`** (using `dim_customer.region` — region as it was on the order date).
- Columns: `kpi TEXT`, `value NUMERIC(12,2)` (rounded to 2 decimals).
- Exact 8 row labels (matching `submission/validation_sheet.csv`):
  1. `Net Sales`
  2. `Orders`
  3. `Average Order Value`
  4. `Net Sales LY`
  5. `Gross Margin %`
  6. `Refunds`
  7. `Return Rate %`
  8. `Net Sales FYTD`

### 4.2 Tier 3 Integrity Views (created in `tier3.sql`)
- `delta_dw.dim_customer_problems` — returns any customer version with a gap or overlap (must return **0 rows**).
- `delta_dw.fact_orphans` — returns any `fact_sales` or `fact_returns` row whose `customer_key` does not exist in `dim_customer` or whose `order_date` falls outside `[valid_from, valid_to]` (must return **0 rows**).

---

## 5. Power BI Model & DAX Contract (`report.pbix`)

### 5.1 CSV Import & Date Types
- Load the 5 CSVs (`dim_date.csv`, `dim_product.csv`, `dim_customer.csv`, `fact_sales.csv`, `fact_returns.csv`).
- Start on `wip/stub_csvs/`, then switch to `wip/real_csvs/` (exported **after `warehouse.sql` + `tier2.sql`, and before `tier3.sql`**).
- Verify column types: `dim_date[full_date]`, `dim_customer[valid_from]`, and `dim_customer[valid_to]` MUST be **Date**.
- Mark `dim_date` as the **Date Table** on `dim_date[full_date]`.

### 5.2 Relationships in Power BI (7 relationships — do NOT add a fact-to-fact relationship in Power BI)
1. `dim_customer[customer_key]` → `fact_sales[customer_key]` (1:*, Active)
2. `dim_customer[customer_key]` → `fact_returns[customer_key]` (1:*, Active)
3. `dim_product[product_key]` → `fact_sales[product_key]` (1:*, Active)
4. `dim_product[product_key]` → `fact_returns[product_key]` (1:*, Active)
5. `dim_date[date_key]` → `fact_sales[order_date_key]` (1:*, **Active**)
6. `dim_date[date_key]` → `fact_sales[ship_date_key]` (1:*, **Inactive / dotted**)
7. `dim_date[date_key]` → `fact_returns[return_date_key]` (1:*, **Active**)

### 5.3 DAX Measures (all stored in table `fact_sales`)
- **Core (10 measures):** `Net Sales`, `Total Cost`, `Orders`, `Average Order Value`, `Gross Margin %`, `Net Sales LY`, `Net Sales FYTD` *(year end `"9/30"`)*, `Refunds`, `Return Rate %`, `Customers` *(distinct `customer_id`, NEVER `customer_key`)*.
- **Tier 2 (+1 measure):** `Net Sales by Ship Date` *(using `USERELATIONSHIP(dim_date[date_key], fact_sales[ship_date_key])`)*.
- **KPI Page visuals:** 8 KPI cards, line chart (`Net Sales` & `Net Sales LY` by `dim_date[year_month]`), 2 slicers (`dim_date[year_month]` and `dim_customer[region]`), and Tier 2 matrix (`Net Sales` by `dim_customer[region]` vs. `dim_customer[current_region]`).
- **Screenshot (`kpi_page.png`):** Page named `KPI`, filtered to **January 2026** (`2026-01`) and **Delta**.
