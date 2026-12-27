# 10 — What Are `crm_log`, `crm_today`, and `crm_late`? (1-to-1 Map to Core, Tier 2, Tier 3)

## Quick Read (30-Second Version)
*(Note: the third file is **`crm_late`** — "late-arriving", not "lead"!)*

They are **3 simulated CRM data drops arriving at 3 different points in time**, mapping **1-to-1** to the 3 project levels:

| Raw Table | Rows | Real-World Meaning | Project Level | Resulting `dim_customer` Versions |
|---|---|---|---|---|
| **`crm_log`** | 38 | **Initial historical dump** when building the warehouse from scratch | **Core** (`warehouse.sql`) | `26` versions (20 customers) |
| **`crm_today`** | 2 | **Today's daily CRM feed** (`2026-12-21`) — normal incremental update | **Tier 2** (`tier2.sql`) | `28` versions (+2 appended) |
| **`crm_late`** | 1 | **Late / backdated correction** (`2025-08-01`) — someone forgot to update CRM months ago! | **Tier 3** (`tier3.sql`) | `29` versions (+1 split in the past) |

- **In Core (`warehouse.sql`), you ONLY read `crm_log`** — completely ignore `crm_today` and `crm_late`.
- `crm_today` and `crm_late` exist **solely** to test the Tier 2 and Tier 3 bonus scenarios!

---

## Deep Dive (How Each File Works in the Real World)

### 1. `crm_log` (38 rows) → Core Initial Load (`warehouse.sql`)
- **Scenario:** Day 1 of building Delta Group's data warehouse. The CRM team hands you an export of every historical customer record from `2025-01-01` to `2026-02-01`.
- **Messiness:** Like real CRM exports, it has **3 exact duplicate rows** and **9 phone-only changes** (`phone` isn't tracked in `dim_customer`).
- **Action:** Clean the noise and build `delta_dw.dim_customer` from scratch (**26 clean SCD Type 2 versions**).

---

### 2. `crm_today` (2 rows) → Tier 2 Daily Incremental Load (`tier2.sql`)
- **Scenario:** Weeks later (on `2026-12-21`), the warehouse is already running in production. Today's nightly CRM batch delivers 2 moves:
  - `K-303` (Mariam Ismail): `Aswan / Upper Egypt` → **`Cairo / Greater Cairo`** (`2026-12-21`)
  - `K-318` (Nour Khalil): `Alexandria / Coast` → **`Cairo / Greater Cairo`** (`2026-12-21`)
- **Why not rebuild `dim_customer` from scratch?** In real production warehouses with millions of customers, you don't drop and rebuild every night—you run a **daily incremental SCD Type 2 load** (`daily_load`) that:
  1. Closes each moved customer's current row on `effective_date - 1` (`2026-12-20`, `is_current = FALSE`).
  2. Inserts the new version starting `2026-12-21` (`valid_to = 9999-12-31`, `is_current = TRUE`) with the next `customer_key` (`27`, `28`).
  3. Is **idempotent (re-runnable)**: if the nightly job accidentally runs twice on `2026-12-21`, the second run detects those changes are already applied and changes **0 rows**!
- **Impact on past facts:** None! All sales happened before `2026-12-21`, so no `fact_sales` rows change `customer_key` (only `current_region` updates).

---

### 3. `crm_late` (1 row) → Tier 3 Late-Arriving Change (`tier3.sql`)
- **Scenario:** A classic real-world data engineering headache! Operations says: *"Oops—we forgot to enter a move in CRM. **`K-310` (Tarek Gamal)** actually moved from `Mansoura / Delta` to **`Alexandria / Coast`** back on **`2025-08-01`**!"*
- **Why this is harder than `crm_today`:**
  - `crm_today` arrived at the **end** of the timeline (`2026-12-21`, after all sales).
  - `crm_late` arrives **in the middle of already-loaded history** (`2025-08-01`), when `K-310` already had a single row spanning `2025-01-01 → 9999-12-31` and sales already loaded under that old `Delta` key!
- **What `tier3.sql` has to do:**
  1. **Split** `K-310`'s version into two contiguous intervals:
     ```
     Before:  [2025-01-01 ──────────────────────────► 9999-12-31]  Delta  (key X)
     After :  [2025-01-01 ──► 2025-07-31]  Delta  (key X, is_current = FALSE)
              [2025-08-01 ──► 9999-12-31]  Coast  (key 29, is_current = TRUE)
     ```
  2. **Re-key past `fact_sales`:** Move `K-310`'s **43 sales lines** (`2,201.83`) with `order_date >= 2025-08-01` from key `X` (`Delta`) to key `29` (`Coast`).
  3. **Re-key past `fact_returns`:** Update `K-310`'s **2 return lines** (`16.51`) so each return stays on the `customer_key` of its original sale.
  4. **Verify integrity:** Both QA views (`dim_customer_problems` for gaps/overlaps, `fact_orphans` for mismatched keys/dates) must return **0 rows**.
