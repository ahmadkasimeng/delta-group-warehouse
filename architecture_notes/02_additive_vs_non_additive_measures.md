# 02 — Additive (`M`) vs. Non-Additive (`NA`) Measures

## Quick Read (30-Second Version)
- **Additive measures (`M`)** like `quantity`, `net_amount`, and `cost_amount` can be safely `SUM()`-ed across any rows (dates, products, customers).
- **Non-additive measures (`NA`)** like `unit_price` and `discount_pct` can **NEVER** be `SUM()`-ed — adding `10% + 5% = 15%` or `$12.50 + $12.50 = $25.00` produces garbage.
- We kept `unit_price` and `discount_pct` in `fact_sales` (labeled `NA`) so line-level detail matches `sales_lines`, while flagging them clearly so nobody ever sums them in SQL or Power BI.

---

## Deep Dive (Why It Actually Happens)

### Why Some Kimball Modelers Drop `unit_price` and `discount_pct`
1. **Preventing accidental `SUM()` in BI tools:** In Power BI, any numeric column defaults to `SUM` if someone drags it onto a chart. Leaving `unit_price` or `discount_pct` in a fact table invites accidental nonsense totals unless you mark them *"Don't summarize"* / badge them `NA`.
2. **The hidden trap of `AVG(discount_pct)`:**
   Suppose you have 2 sales lines:
   - Line A: `1` item at `$10`, `discount_pct = 10%` (`$1` discount)
   - Line B: `100` items at `$10` (`$1,000` gross), `discount_pct = 0%` (`$0` discount)
   - `AVG(discount_pct)` says **`5%`**, even though you only gave `$1` off out of `$1,010` (**`0.1%`** actual discount)!
   - **Kimball textbook fix when discount reporting is needed:** Instead of storing `discount_pct`, store two **additive** money columns: `gross_amount` (`quantity × unit_price`) and `discount_amount` (`gross_amount - net_amount`). Then true discount % is always:
     $$\text{Weighted Discount \%} = \frac{\sum \text{discount\_amount}}{\sum \text{gross\_amount}} \times 100$$
3. **Price redundancy in this dataset:** In Delta Group's data, `sales_lines.unit_price` equals `products.list_price` on all 1,099 rows.

### Why Keeping Them (Tagged `NA`) Is Still Valid
1. **Historical price preservation:** In real businesses, `dim_product.list_price` changes over time. Storing transaction `unit_price` on `fact_sales` preserves the exact price charged on that order date without needing SCD Type 2 on `dim_product`.
2. **Slicing by discount tier:** Because `discount_pct` only takes discrete values (`0`, `5`, `10`), analysts can use it like a category/filter (*"How much revenue came from 10%-discounted lines?"*) — as long as they **never** aggregate it with `SUM()`.

### Summary Rule
| Badge | Meaning | Examples | Allowed Aggregations |
|---|---|---|---|
| **`M`** | Additive measure | `quantity`, `net_amount`, `cost_amount`, `return_qty`, `refund_amount` | `SUM`, `AVG`, `MIN`, `MAX` |
| **`NA`** | Non-additive | `unit_price`, `discount_pct` | Filter/group by, or `MIN`/`MAX` — **never `SUM`**, be careful with `AVG`! |
| **`DD`** | Degenerate attribute | `reason` (and `sales_order_id` for `COUNT(DISTINCT)`) | Group by, filter, `COUNT(DISTINCT)` |
