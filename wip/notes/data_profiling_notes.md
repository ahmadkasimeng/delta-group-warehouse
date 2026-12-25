# Raw Data Profiling & Evidence Notes (Role 6 — Internal Scratchpad)

> **Why this matters:** **30% of the Quality grade** is *"Decisions (grain, Type 2 rules, which date dates a return) are justified with facts from the data."*
> Fill these exact facts from `delta_raw` during Wave 1, then reuse them in `submission/team_note.md`, `submission/design_note.md`, and the Walkthrough video.

---

## 1. `delta_raw.crm_log` Noise & SCD Type 2 Evidence
- Total raw rows: `38` → Clean SCD Type 2 versions: `26` across `20` unique customers (`12` noise rows removed).
- Exact duplicate rows found: `[count + example customer_id & date]`
- Phone-only change rows found (ignored): `[count + example customer_id & date]`
- Customers who actually moved regions (justify SCD Type 2): `[list customer_id, old region -> new region, effective_date]`

## 2. Fact Grain & Return-Date Evidence
- `sales_lines`: `1,099` rows across `[distinct sales_order_id count]` orders → proves grain is **one row per sales line** (`sales_order_id, line_no`), not one row per order.
- `returns`: `97` rows, max `1` return per `(sales_order_id, line_no)`.
- Returns dated in a **different month** than their original `order_date`: `[count + concrete example return_id, order_date vs return_date]` → justifies dating returns by `return_date` while keeping `customer_key` from the original sale.

## 3. Surrogate Key vs. Business Key Trap (Q1 2026)
- Customers who bought in Jan–Mar 2026: `20` by `customer_id`, vs. `21` if you mistakenly count `customer_key`.
- Which customer moved during Q1 2026 and bought under both versions? `[customer_id + effective_date]`

## 4. Tier 2 & Tier 3 Facts
- `crm_today` (`2026-12-21`): `K-303` (`Upper Egypt` → `Greater Cairo`), `K-318` (`Coast` → `Greater Cairo`).
- Why Jan 2026 Delta drops from `1,207.24` (as it was) to `1,137.94` (as it is TODAY): `[which customer moved out of Delta after Jan 2026?]`
- `crm_late`: `K-310` moved from `Delta` to `Coast` on `2025-08-01` → `43` sales lines worth `2,201.83` shift from Delta to Coast.

## 5. Walkthrough Step 5 — One Problem We Met, Found & Fixed
*(Record a real bug caught during integration/QA so Role 1 can present it clearly in the video!)*
- **What went wrong:** `[describe]`
- **How we caught it:** `[check_project() / verify_all.sql / validation_sheet.csv]`
- **How we fixed it:** `[exact fix]`
