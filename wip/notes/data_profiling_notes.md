# Raw Data Profiling & Evidence Notes (Verified Facts)

> Verified directly from `starter/data/*.csv` and live PostgreSQL 19.0 (`delta_group`, `Africa/Cairo`).

---

## 1. `delta_raw.crm_log` Noise & SCD Type 2 Evidence
- Total raw rows: **`38`** → Clean SCD Type 2 versions: **`26`** across **`20`** unique customers (**`12`** noise rows removed).
- **3 exact duplicate rows** removed:
  - `K-320` (`2025-01-01`, Alexandria / Coast, `01047924850`)
  - `K-302` (`2025-01-01`, Aswan / Upper Egypt, `01049130746`)
  - `K-302` (`2025-05-10`, Cairo / Greater Cairo, `01030551868`)
- **9 phone-only change rows** ignored (`phone` is not tracked and not stored in `dim_customer`):
  - `K-302` (`2025-02-01`), `K-303` (`2025-02-05`), `K-306` (`2025-02-03`), `K-307` (`2025-01-23`), `K-311` (`2025-01-31`), `K-313` (`2025-02-14`), `K-314` (`2025-02-20`), `K-317` (`2025-02-14`), `K-320` (`2025-02-04`).
- **6 real SCD Type 2 transitions** across 5 customers:
  - `K-302`: Upper Egypt → Greater Cairo (`2025-05-10`)
  - `K-305`: Greater Cairo → Delta (`2025-09-01`) **and** Delta → Upper Egypt (`2026-02-01`) *(3 versions!)*
  - `K-308`: Coast → Greater Cairo (`2025-11-01`)
  - `K-311`: Coast → Delta (`2026-01-05`)
  - `K-315`: Delta → Greater Cairo (`2025-07-20`)

## 2. Fact Grain, Role-Playing Dates & Return-Date Evidence
- `sales_lines`: **`1,099`** rows across **`540`** distinct orders (`SUM(net_amount) = 59,408.01`) → proves grain is **one row per sales line** (`sales_order_id, line_no`).
- **`113` of `1,099` sales lines (10.3%)** ship in a later month than `order_date` → justifies inactive `ship_date_key` (`USERELATIONSHIP`: Jan 2026 Delta = `1,417.50` vs. `1,207.24` by order date).
- `returns`: **`97`** rows (`SUM(refund_amount) = 2,762.13`), max `1` return per `(sales_order_id, line_no)`, `0` missing sales lines.
- **`50` of `97` returns (51.5%)** occur in a **different calendar month** than their original `order_date` → justifies separate `fact_returns` dated by `return_date_key` while copying `customer_key` from `fact_sales`.

## 3. Surrogate Key vs. Business Key Trap (Q1 2026)
- Customers who bought in Jan–Mar 2026: **`20`** by `customer_id`, vs. **`21`** by `customer_key`.
- Reason: **`K-305` (Noha Hany)** moved from `Delta` to `Upper Egypt` on `2026-02-01` and bought under both `customer_key = 7` (`Delta`, Jan 2026) and `customer_key = 8` (`Upper Egypt`, Feb–Mar 2026).

## 4. Tier 2 & Tier 3 Facts
- `crm_today` (`2026-12-21`): `K-303` (`Upper Egypt` → `Greater Cairo`), `K-318` (`Coast` → `Greater Cairo`, shifting `$257.44` of Jan 2026 Coast sales to Greater Cairo in the Tier 2 matrix).
- Why Jan 2026 Delta drops from `1,207.24` (as it was) to `1,137.94` (as it is TODAY): **`K-305`**'s `$69.30` of Jan 2026 Delta sales move to `Upper Egypt` under `current_region`.
- `crm_late`: `K-310` moved from `Delta` to `Coast` on `2025-08-01` → **`43`** sales lines worth **`2,201.83`** and **`2`** returns worth **`16.51`** move from `Delta` to `Coast`; `dim_customer` grows from `28` to `29` versions; both integrity views return **`0`** rows.

## 5. Walkthrough Step 5 — Real Problems Caught & Fixed
- **Catch #1 (Core — `dim_date`):** `generate_series(date, date, interval '1 day')` on `Africa/Cairo` lost `2026-12-31` (729 rows) due to midnight DST jump; caught by `check_project()` and fixed with `DATE '2025-01-01' + generate_series(0, 729)`.
- **Catch #2 (Tier 3 QA):** Initial `tier3.sql` left `current_region = 'Delta'` stale on `K-310` after splitting to `Coast`; caught by `wip/qa/verify_all.sql` and fixed with a post-split `current_region` refresh + `LEFT JOIN` hardening in `fact_orphans`.
