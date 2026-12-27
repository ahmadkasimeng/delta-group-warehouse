# 07 — `region` vs. `current_region` (Type 2 vs. 3 vs. 6) & Why `valid_from`/`valid_to` Don't Link to `dim_date`

## Quick Read (30-Second Version)
1. **`region` is NOT `previous_region`!**
   - `current_region` + `previous_region` on **one row** is **SCD Type 3** (only remembers 1 move).
   - In **SCD Type 2**, `region` means **"Region As It Was"** during that row's `[valid_from, valid_to]` window (on historical rows it's the old region; on the `is_current = TRUE` row it *is* the current region!).
   - Adding `current_region` onto every Type 2 row in Tier 2 turns it into **SCD Type 6** (hybrid: lets you slice sales both *"as it was"* and *"as it is today"*).
2. **Why `valid_from` and `valid_to` are plain `DATE`s (NOT FKs to `dim_date`):**
   - `valid_to = '9999-12-31'` **does not exist in `dim_date`** (`2025–2026` only) → an FK would crash!
   - They are **ETL validity metadata** used for `BETWEEN` and `date - 1` math, not business event dates you slice KPIs by.
   - Linking `dim_date → dim_customer` creates **snowflaking** and a **circular filter loop in Power BI** (`dim_date → dim_customer → fact_sales` colliding with `dim_date → fact_sales`).

---

## Deep Dive (Why It Actually Happens)

### Part A: Why `region` Is NOT `previous_region` (SCD Type 2 vs. Type 3 vs. Type 6)

Many lecture slides introduce **SCD Type 3** right next to Type 2, which is where `previous_region` + `current_region` comes from:

| SCD Type | How It Works | Example for `K-305` (Cairo → Delta → Upper Egypt) | Limitation / Superpower |
|---|---|---|---|
| **Type 1** | Overwrite in place | 1 row: `Upper Egypt` | Loses all history. |
| **Type 2** *(our Core `dim_customer`)* | Add a new row per change (`valid_from`, `valid_to`, `is_current`) | 3 rows: `Greater Cairo`, `Delta`, `Upper Egypt` | Keeps **unlimited** history; `region` means **"region during this version"** (not "previous"!). |
| **Type 3** *(lecture slides!)* | Add a `previous_region` column on the same row | 1 row: `current = Upper Egypt`, `previous = Delta` | **Forgets `Greater Cairo`!** Can only remember 1 move back. |
| **Type 6** *(Type 1 + 2 + 3 = 6 — our Tier 2!)* | Keep all Type 2 rows **AND** overwrite a `current_region` column across every row of that customer | All 3 rows keep their own `region` ("as it was"), AND all 3 get `current_region = 'Upper Egypt'` ("as it is today") | Best of both worlds: management can compare historical revenue by **region then** (`region`) right next to **region today** (`current_region`). |

Look at `K-305`'s 3 rows after Tier 2:

| `customer_key` | `customer_id` | `region` *(As It Was)* | `current_region` *(As It Is Today)* | `valid_from` | `valid_to` | `is_current` |
|---|---|---|---|---|---|---|
| `6` | `K-305` | `Greater Cairo` | `Upper Egypt` | `2025-01-01` | `2025-08-31` | `FALSE` |
| `7` | `K-305` | `Delta` | `Upper Egypt` | `2025-09-01` | `2026-01-31` | `FALSE` |
| `8` | `K-305` | `Upper Egypt` | `Upper Egypt` | `2026-02-01` | `9999-12-31` | `TRUE` |

Notice why calling `region` *"previous_region"* breaks immediately:
- On row `8`, `region` is her **current** region (`Upper Egypt`).
- On row `6`, `region` is her **two-moves-ago** region (`Greater Cairo`), not just her previous one!

---

### Part B: Why `valid_from` & `valid_to` Are Plain `DATE`s (Not FKs to `dim_date`)

#### 1. The `'9999-12-31'` Sentinel Date Doesn't Exist in `dim_date`
`dim_date` holds 730 rows (`2025-01-01` to `2026-12-31`). Every open/current customer row has `valid_to = DATE '9999-12-31'`. If `valid_to` had a foreign key to `dim_date(date_key)`, PostgreSQL would reject every single current row unless you polluted `dim_date` with a fake `9999-12-31` row (which would break Power BI's *"Mark as Date Table"* rule requiring contiguous dates with no gaps!).

#### 2. Real `DATE` Arithmetic vs. Broken Integer Key Arithmetic
In ETL for SCD Type 2, you constantly calculate "the day before the next version started":
- With `DATE`: `DATE '2026-01-01' - 1` = **`2025-12-31`** ✅
- With integer `date_key`: `20260101 - 1` = **`20260100`** ❌ (not a valid date!)

And nobody builds a KPI chart like *"Net Sales grouped by whether the customer's `valid_from` fell on a Friday/Saturday weekend."* `valid_from` / `valid_to` are **technical SCD metadata**, not business events.

#### 3. Is Linking Dimensions Together Forbidden? (Snowflaking & Power BI Loops)
- **In SQL / Kimball theory:** Linking one dimension to another (called **snowflaking** or an **outrigger dimension**) is *not* strictly illegal—e.g., an outrigger `dim_date` for `customer_signup_date` occasionally exists if analysts genuinely slice customers by signup fiscal year.
- **In Star Schemas & Power BI:** You avoid dimension-to-dimension links whenever possible because:
  1. Keeping dimensions flat keeps joins simple and fast.
  2. In Power BI, connecting `dim_date → dim_customer` creates a **filter triangle (ambiguous path)**:
     ```
     dim_date ──► dim_customer ──► fact_sales
        └────────────────────────────▲
     ```
     Power BI forbids two active paths from `dim_date` to `fact_sales`, so it would force one relationship inactive anyway!

**Summary Rule:** Only create foreign keys to `dim_date` for **business event dates on fact tables** (`order_date_key`, `ship_date_key`, `return_date_key`). Keep SCD validity columns (`valid_from`, `valid_to`) as plain `DATE` columns on the dimension.
