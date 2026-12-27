# 03 — Composite Foreign Keys & `UK` (`1 : 0..1` Relationships)

## Quick Read (30-Second Version)
- **`UK` = Unique Key** (an alternate/candidate key enforced by a SQL `UNIQUE` constraint).
- In SQL, **`FK` alone = `1 : 0..*`** (one-to-many). Putting **`FK + UK` on the same column(s) = `1 : 0..1`** (at most one return per sales line!).
- A composite primary key `(sales_order_id, line_no)` MUST be referenced by **one single composite foreign key** — never two separate single-column FKs.

---

## Deep Dive (Why It Actually Happens)

### 1. How `FK` + `UK` Creates `1 : 0..1`
In `fact_returns`, there are **two candidate keys**:
1. `return_id` → chosen as the minimal single-column **Primary Key (`PK`)**.
2. `(sales_order_id, line_no)` → an **alternate candidate key (`UK`)**, because the business rule says *"at most one return per sales line."*

Look at what each constraint enforces in PostgreSQL:
```sql
CONSTRAINT fk_fact_returns_sales_line
    FOREIGN KEY (sales_order_id, line_no)
    REFERENCES delta_dw.fact_sales (sales_order_id, line_no),  -- enforces "must exist in fact_sales" (||)

CONSTRAINT uk_fact_returns_sales_line
    UNIQUE (sales_order_id, line_no)                           -- enforces "at most 1 return per line" (O|)
```
- **Without `UK`:** PostgreSQL would allow two different rows (`RT-0001` and `RT-9999`) to both point to `('KO5014', 2)`, violating *"at most one return per sales line."*
- **With `FK` + `UK`:** Every return must match **1** real sale (`||`), and every sale can have **0 or 1** return (`O|`).

### 2. Why Splitting `(sales_order_id, line_no)` Into Two Separate FKs Is Broken

#### A. PostgreSQL rejects it immediately
A Foreign Key can **only** point to a `PRIMARY KEY` or `UNIQUE` column(s) in the parent table. In `fact_sales`:
- `sales_order_id` is **not** unique (`KO5002` has 2 rows: line 1 and line 2).
- `line_no` is **not** unique (`line_no = 1` appears 540 times).
- Only the **pair** `(sales_order_id, line_no)` is unique.

Trying to define two separate FKs produces:
> `ERROR: there is no unique constraint matching given keys for referenced table "fact_sales"`

#### B. Logically, two separate FKs would allow phantom (fake) returns!
Real rows in `sales_lines.csv`:
- `KO5002` has lines `1` and `2`.
- `KO5003` has **only line `1`** (no line `2`).

Suppose a corrupt return arrives for `('KO5003', 2)`:
- Separate check 1: Does `'KO5003'` exist in `fact_sales`? **Yes.**
- Separate check 2: Does `2` exist somewhere in `fact_sales`? **Yes (on `KO5002`).**
- Two separate checks would **accept `('KO5003', 2)`** even though order `KO5003` never had a line 2!

Only **one composite FK** verifies that `'KO5003'` and `2` appear **together on the exact same row**.

### 3. Diagram & `check_project()` Rule
- **1 Foreign Key constraint = 1 relationship line** on an ER diagram (even when the key spans 2 columns).
- PostgreSQL's `pg_constraint` also counts a composite FK as **1** constraint, which is why `delta_dw` has **exactly 8 foreign keys** (`4` on `fact_sales` + `3` dimension FKs on `fact_returns` + `1` composite FK #8 from `fact_returns` to `fact_sales`).

### 4. Where Else `UK` Appears in Our Diagram
- `dim_date.full_date` (`UK`): unique date alongside integer `date_key` (`PK`); required for Power BI's Date Table.
- `dim_product.product_code` (`BK, UK`): unique natural business key alongside surrogate `product_key` (`PK`).
- `dim_customer.(customer_id, valid_from)` (`UK`): `customer_id` alone is **NOT** `UK` (SCD Type 2 repeats `customer_id` across versions), so uniqueness holds only on `(customer_id, valid_from)`.
