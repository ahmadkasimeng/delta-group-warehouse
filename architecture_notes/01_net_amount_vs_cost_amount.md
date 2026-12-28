# 01 — Net Amount vs. Cost Amount (`Revenue` vs. `COGS`)

## Quick Read (30-Second Version)
- **`net_amount`** = **Revenue** — what the **customer paid** Delta Group (after any discount).
- **`cost_amount`** = **COGS (Cost of Goods Sold)** — what **Delta Group paid its supplier** to acquire those units.
- **`cost_amount` is always smaller than `net_amount` even at 0% discount** because Delta Group sells items for more than it buys them. The gap (`net_amount - cost_amount`) is **Gross Profit**.

---

## Deep Dive (Why It Actually Happens)

### The Exact Formulas in `starter/data/sales_lines.csv`
Verified across all **1,099 rows** (zero mismatches):

1. **Revenue after discount:**
   $$\text{net\_amount} = \text{quantity} \times \text{unit\_price} \times \left(1 - \frac{\text{discount\_pct}}{100}\right)$$
2. **Supplier cost (COGS):**
   $$\text{cost\_amount} = \text{quantity} \times \text{unit\_cost}$$
   Notice `discount_pct` does **not** appear in `cost_amount`! Giving a customer a 10% discount shrinks what the *customer pays you*, not what *you paid your supplier*.

### Real Numbers from Delta Group's 4 Products

| Product | Selling `unit_price` | Delta's `unit_cost` | Base Markup per Unit |
|---|---|---|---|
| `P-100` Water bottle | `12.50` | `7.80` | `+4.70` |
| `P-200` Notebook A5 | `7.25` | `4.10` | `+3.15` |
| `P-300` Pen set | `4.00` | `2.20` | `+1.80` |
| `P-400` Phone stand | `9.75` | `5.90` | `+3.85` |

### Side-by-Side Example (Same Product `P-100`, Same Quantity `8`)
- **Row `KO5002`, line 1 (`discount_pct = 0%`):**
  - `net_amount = 8 × 12.50 = 100.00`
  - `cost_amount = 8 × 7.80 = 62.40`
  - Gross Profit = `100.00 - 62.40 = 37.60` → Gross Margin = **37.6%**
- **Row `KO5007`, line 1 (`discount_pct = 10%`):**
  - `net_amount = 8 × 12.50 × 0.90 = 90.00`
  - `cost_amount = 8 × 7.80 = 62.40` *(unchanged!)*
  - Gross Profit = `90.00 - 62.40 = 27.60` → Gross Margin = **30.7%**

### Why Both Live in `fact_sales`
Both `net_amount` and `cost_amount` are **additive measures (`M`)** — you can safely `SUM()` them over any slice of dates, regions, or products to compute:
$$\text{Gross Margin \%} = \frac{\sum \text{net\_amount} - \sum \text{cost\_amount}}{\sum \text{net\_amount}} \times 100$$
