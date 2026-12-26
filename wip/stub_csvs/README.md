# Stub CSVs (Created by Role 1 → Used Immediately by Role 5)

> **Why this folder exists:** So the Power BI developer (**Role 5**) does **not** sit idle waiting for `warehouse.sql` and `tier2.sql` to finish!

## Instructions for Role 1 (Data Modeler) — Do This First (10 Minutes)
Create **5 tiny CSV files** (UTF-8, comma-separated, header on) right inside this folder with **5–10 dummy rows each** using the **exact headers** from [`../../SCHEMA_CONTRACT.md`](../../SCHEMA_CONTRACT.md):

1. `dim_date.csv`
   ```csv
   date_key,full_date,year,quarter,month,month_name,year_month,day_name,is_weekend,fiscal_year,fiscal_month
   ```
   *Tip:* Include dates across at least **2025-01**, **2025-10**, and **2026-01** so `Net Sales LY` and `Net Sales FYTD` can be tested cleanly.

2. `dim_product.csv`
   ```csv
   product_key,product_code,product_name,category,list_price
   ```

3. `dim_customer.csv` *(IMPORTANT: include `current_region` now so Role 5 can build the Tier 2 matrix immediately!)*
   ```csv
   customer_key,customer_id,customer_name,city,region,channel,valid_from,valid_to,is_current,current_region
   ```
   *Tip:* Include at least one customer with **2 versions** (two different `customer_key`s, same `customer_id`, different `region` vs `current_region`) so Role 5 can verify `Customers` and the Tier 2 matrix.

4. `fact_sales.csv`
   ```csv
   sales_order_id,line_no,order_date_key,ship_date_key,customer_key,product_key,quantity,net_amount,cost_amount,unit_price,discount_pct
   ```
   *Tip:* Make sure `order_date_key`, `ship_date_key`, `customer_key`, and `product_key` match keys in your stub dimensions!

5. `fact_returns.csv`
   ```csv
   return_id,sales_order_id,line_no,return_date_key,customer_key,product_key,return_qty,refund_amount,reason
   ```

Once these 5 files are committed/uploaded here, **ping Role 5 immediately** so Power BI development begins in parallel.
