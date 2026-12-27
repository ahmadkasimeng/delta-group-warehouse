# 06 — Business Keys (`BK`), Surrogate Keys (`PK`), and When `BK` Is Also `UK`

## Quick Read (30-Second Version)
- **`BK` = Business Key** (also called **Natural Key** or **Durable Key**): the real-world ID coming from the source system (`P-100`, `K-305`), as opposed to the **Surrogate Key (`PK`)** that the warehouse generates (`1, 2, 3...`).
- **Why `dim_product.product_code` is `BK, UK`:** `dim_product` has no history versions (SCD Type 1 — 1 row per product), so `product_code` is unique across the whole table (`UK`, a true candidate key).
- **Why `dim_customer.customer_id` is `BK` ONLY (no `UK`!):** `dim_customer` is **SCD Type 2**, so the same `customer_id` (`K-305`) repeats across multiple version rows — it is **NOT** unique on its own and cannot be a candidate key alone (only `(customer_id, valid_from)` together is `UK`).

---

## Deep Dive (Why It Actually Happens)

### 1. Three Types of Keys in a Data Warehouse Dimension

| Tag | Full Name | Who Creates It? | Example in `delta_dw` | Purpose |
|---|---|---|---|---|
| **`PK`** | Surrogate Primary Key | The Data Warehouse (`ROW_NUMBER()` / `IDENTITY`) | `product_key = 1`, `customer_key = 7` | Fast integer joins from fact tables; insulates the warehouse from source-system changes; **mandatory** for SCD Type 2. |
| **`BK`** | Business Key (Natural / Durable Key) | Source operational system (ERP / CRM) | `product_code = 'P-100'`, `customer_id = 'K-305'` | Identifies the real-world entity across time, ETL loads, and distinct counts (`COUNT(DISTINCT customer_id)`). |
| **`UK`** | Unique Key (Alternate / Candidate Key) | Database `UNIQUE` constraint | `dim_product.product_code`, `dim_date.full_date`, `dim_customer.(customer_id, valid_from)` | Guarantees no duplicate rows for that column (or column pair). |

### 2. Why `BK` ≠ `UK` in SCD Type 2
Compare our two dimensions side-by-side:

- **`dim_product` (No history / SCD Type 1):**
  - 4 products → 4 rows.
  - `'P-100'` appears **once**.
  - Therefore `product_code` is **both** a Business Key (`BK`) **and** a Unique Candidate Key (`UK`).
  - Why still create surrogate `product_key`?
    1. **Future-proofing:** As you noticed, if Delta Group later decides to track historical `list_price` changes using SCD Type 2 on `dim_product`, `product_code` will start repeating (`BK` only, no longer `UK`), while `fact_sales.product_key` already supports versioning without redesigning the fact table!
    2. **Performance & insulation:** Joining facts on a compact 4-byte `INT` (`product_key`) is faster than joining on variable-length `TEXT` (`'P-100'`), and protects the warehouse if the ERP ever renames product codes or merges two systems with colliding codes.

- **`dim_customer` (SCD Type 2):**
  - 20 customers → 26 rows (28 in Tier 2, 29 in Tier 3).
  - `'K-305'` appears **3 times** (`customer_key = 6, 7, 8`).
  - Therefore `customer_id` is a **`BK` (Business Key)** — it tells you *which human customer* all 3 rows belong to — but it is **NOT `UK`** and **NOT a candidate key** on its own!
  - The actual composite candidate key (`UK`) is `(customer_id, valid_from)`, because a customer can start at most one version on any given effective date.

### 3. Why Keeping `BK` (`customer_id`) Is Essential Even When You Join on Surrogate `PK` (`customer_key`)
You join `fact_sales` → `dim_customer` on **`customer_key`** (to freeze the historical region), **but** you count unique customers using **`BK` (`customer_id`)**:
- `COUNT(DISTINCT customer_key)` = counts *customer versions* (`21` in Q1 2026 — wrong!).
- `COUNT(DISTINCT customer_id)` = counts *unique real-world customers* (`20` in Q1 2026 — right!).

That's why Kimball also calls `BK` the **Durable Key** — it stays constant across every SCD Type 2 version of the same person or product!
