# 05 — SCD Type 2, Role-Playing Dates, Return Dating & the Cairo DST Bug

## Quick Read (30-Second Version)
- **SCD Type 2 (`dim_customer`):** Keeps history by adding a new row (`customer_key`) whenever a tracked attribute (`city`, `region`, `channel`) changes. Ignore noise (exact duplicates + `phone`-only edits).
- **Never count `customer_key` for "How many customers?":** Count `DISTINCT customer_id` — otherwise a customer who moved during the quarter gets counted twice (`21` instead of `20`).
- **Role-playing `dim_date`:** One date table plays 3 roles (`order_date_key` ACTIVE, `ship_date_key` INACTIVE/dotted, `return_date_key` ACTIVE).
- **Cairo DST trap:** In PostgreSQL on `Africa/Cairo` timezone, generate `dim_date` with `DATE '2025-01-01' + generate_series(0, 729)` so daylight saving doesn't drop a day (729 vs 730 rows).

---

## Deep Dive (Why It Actually Happens)

### 1. Why SCD Type 2 Exists in Delta Group
Management's #1 complaint: *"The sales report changes every time a customer moves to another region."*
- If you overwrite `region` in place (**SCD Type 1**), a customer who lived in `Delta` in January and moved to `Upper Egypt` in February suddenly moves all their January sales to `Upper Egypt`!
- **SCD Type 2** solves this by creating version rows with `[valid_from, valid_to]` ranges and assigning each version its own surrogate **`customer_key`**.
- When loading `fact_sales`, you join on **both** the business key and the date window:
  ```sql
  ON s.customer_id = c.customer_id
 AND s.order_date BETWEEN c.valid_from AND c.valid_to
  ```
  *(Never join on `customer_id` alone — that multiplies every sales line by the customer's number of versions!)*

### 2. What Actually Happened Inside `crm_log.csv` (38 → 26 Rows)
- **3 exact duplicate rows** removed (`K-320` on `2025-01-01`; `K-302` on `2025-01-01` and `2025-05-10`).
- **9 phone-only changes** ignored (`phone` is not tracked and not stored in `dim_customer`).
- **6 real transitions** across 5 customers (`K-302`, `K-308`, `K-311`, `K-315`, and **`K-305` who moved twice**: `Greater Cairo → Delta → Upper Egypt`).
- Result: `20` initial rows + `6` transitions = **26 versions** of **20 customers**.

### 3. Why Counting `customer_key` Gives `21` Instead of `20` in Q1 2026
Customer **`K-305` (Noha Hany)** moved from `Delta` to `Upper Egypt` on `2026-02-01` and placed orders both **before** and **after** moving:
- Jan 2026 orders → `customer_key = 7` (`Delta`)
- Feb–Mar 2026 orders → `customer_key = 8` (`Upper Egypt`)
- `COUNT(DISTINCT customer_id)` = **`20`** (correct — 1 human being!)
- `COUNT(DISTINCT customer_key)` = **`21`** (wrong — counted Noha twice!)

### 4. Role-Playing `dim_date` (Active vs. Inactive) & Return Dating
- **Order Date vs. Ship Date (`fact_sales`):** Power BI allows only **one active path** between two tables (`dim_date` and `fact_sales`). So `order_date_key` is **ACTIVE** (default for all KPIs) and `ship_date_key` is **INACTIVE (dotted)**, turned on inside a single measure using `CALCULATE([Net Sales], USERELATIONSHIP(dim_date[date_key], fact_sales[ship_date_key]))`. Because **113 of 1,099 sales lines (10.3%)** ship in a later month than they were ordered, Jan 2026 Delta Net Sales is `1,207.24` by order date vs. `1,417.50` by ship date.
- **Why returns use `return_date` (`fact_returns`):** **50 of 97 returns (51.5%)** happen in a later calendar month than the original order. Dating `fact_returns` by `return_date_key` (ACTIVE to `dim_date`) ensures refunds hit the month the money actually left Delta Group, while keeping `customer_key` from the original sale attributes the refund to the original sales region.

### 5. The Africa/Cairo DST Bug in PostgreSQL (Hager's Catch!)
- Using `generate_series(DATE '2025-01-01', DATE '2026-12-31', INTERVAL '1 day')` casts dates to `timestamp with time zone`. On servers set to `Africa/Cairo`, adding `INTERVAL '1 day'` across the midnight DST spring-forward shift can skip a calendar date and return **729 rows** instead of **730**!
- Fix: add plain integers to a `DATE`:
  ```sql
  SELECT DATE '2025-01-01' + n AS full_date
  FROM generate_series(0, 729) AS n
  ```
  Integer date arithmetic is timezone-free and **always** produces exactly **730 rows**.
