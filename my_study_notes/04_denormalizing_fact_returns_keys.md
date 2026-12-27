# 04 — Why `fact_returns` Copies `customer_key` & `product_key`

## Quick Read (30-Second Version)
- In raw OLTP data (`returns.csv`), `customer` and `product` aren't stored because you could look them up through `sales_lines` (that's 3NF — no redundancy).
- In a **data warehouse (`delta_dw`)**, we **intentionally copy** `customer_key` and `product_key` onto `fact_returns` so both fact tables connect **directly** to the same 3 shared dimensions (`dim_date`, `dim_customer`, `dim_product`).
- **Simple reason:** Makes analytics queries fast & clean.
- **Technical reasons (read below when ready):** Avoids fact-to-fact joins / fan-outs, makes Power BI slicers actually work on `Refunds`, and only requires one small trade-off when historical keys change.

---

## Deep Dive (Why It Actually Happens)

### 1. OLTP (3NF) vs. OLAP (Kimball Galaxy Schema)
- **OLTP (`delta_raw`):** Optimized for **writing** transactions cleanly without duplicating data. `returns` only stores `(sales_order_id, line_no)` to point back to `sales_lines`.
- **OLAP (`delta_dw`):** Optimized for **reading, slicing, and BI dashboards**. Kimball's golden rule: **every fact table should carry foreign keys to every conformed dimension you want to slice it by** — it should **never** have to climb through *another* fact table to reach a dimension!

---

### 2. What Is a Fact-to-Fact Join / Fan-Out Problem?
Suppose `fact_returns` did **not** have `customer_key` or `product_key`. To answer *"Total Refunds by Region"*, you'd have to write:
```sql
SELECT c.region, SUM(r.refund_amount)
FROM fact_returns r
JOIN fact_sales s   ON r.sales_order_id = s.sales_order_id AND r.line_no = s.line_no  -- fact-to-fact join!
JOIN dim_customer c ON s.customer_key = c.customer_key
GROUP BY c.region;
```
Why warehouses avoid fact-to-fact joins:
1. **Scale / Performance:** In production, both fact tables can have **hundreds of millions of rows**. Joining two giant fact tables on every dashboard refresh is brutally slow.
2. **Fan-Out Risk (Double Counting!):** A **fan-out** happens whenever you join two tables where one row matches *multiple* rows on the other side, multiplying your numbers!
   - Here, `fact_sales` → `fact_returns` happens to be `1 : 0..1` (safe), **but** imagine what happens if you ever join `fact_sales` (`1..*` lines per order) to another order-level fact table, OR if a business later allows **partial/multiple returns per sales line** (`1 : 0..*`)! If 1 sales line (`$100`) gets returned in 2 pieces (`$30` + `$20`), joining `fact_sales` to `fact_returns` turns that single `$100` sale into **2 rows = `$200` of fake Net Sales**!
   - Keeping `fact_sales` and `fact_returns` as **separate, independent stars** queried through shared dimensions completely eliminates fan-out traps.

---

### 3. Why Power BI Literally Breaks Without Them (Visual Filter Trace!)
In Power BI, filters **flow downhill along relationship arrows** (`1` side → `*` side, i.e. Dimension → Fact).

#### First: Why we do NOT link `fact_returns` to `fact_sales` in Power BI
Imagine what would happen if you connected `fact_sales → fact_returns` in Power BI **and** clicked **`year_month = 2026-01`** on the slicer:
```
dim_date (2026-01)
   ├──(active)──► fact_sales (filters to ONLY orders placed in Jan 2026)
   │                  └──(if linked!)──► fact_returns (KILLS returns made in Jan 2026 for Dec 2025 orders!)
   └──(active)──► fact_returns (wants ALL returns dated in Jan 2026!)
```
That creates two conflicting filter paths from `dim_date` to `fact_returns` (**ambiguous path** — Power BI actually refuses to keep both active!). So in Power BI, **`fact_sales` and `fact_returns` are NEVER linked directly** (only the 7 dimension-to-fact relationships exist).

#### Second: Now trace what happens when the user clicks **`Region = Delta`**!
- **WITHOUT `customer_key` on `fact_returns`:**
  ```
  dim_customer (Region = Delta)
     └──► fact_sales   ✅ filtered to Delta!
          fact_returns ❌ NO ARROW REACHES IT! Shows refunds for ALL OF EGYPT!
  ```
- **WITH `customer_key` (and `product_key`) copied onto `fact_returns`:**
  ```
  dim_customer (Region = Delta)
     ├──► fact_sales   ✅ Net Sales for Delta (orders in Jan 2026)
     └──► fact_returns ✅ Refunds for Delta (returns dated in Jan 2026)
  ```
  **One slicer filters both KPIs cleanly, independently, and with zero ambiguity!**

---

### 4. The One Trade-Off of Denormalization (Simple Preview of "Tier 3")
Whenever you copy data into two places (`customer_key` stored in **both** `fact_sales` and `fact_returns`), there is one rule you must respect:
> **If the original changes, you must update the copy too.**

Later in the project (**Tier 3**, optional advanced SQL), a late-arriving CRM correction tells us that customer `K-310` actually moved from `Delta` to `Coast` back in August 2025:
1. We split `K-310`'s row in `dim_customer` to create the new `customer_key` for `Coast`.
2. We update `fact_sales.customer_key` for `K-310`'s sales from August 2025 onward (43 sales lines).
3. **Because `fact_returns` holds a redundant copy of `customer_key`**, we **also** update `fact_returns.customer_key` to match its original row in `fact_sales` (2 return lines).

*(And THAT is why keeping **FK #8** in PostgreSQL—linking `fact_returns` back to `fact_sales`—is so useful in SQL even though we don't link it in Power BI: it guarantees every return has an exact parent sale to sync from!)*
