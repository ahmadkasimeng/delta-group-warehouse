# 08 — The PostgreSQL `Africa/Cairo` DST Bug (729 Rows Instead of 730)

## Quick Read (30-Second Version)
When you run `generate_series(DATE '2025-01-01', DATE '2026-12-31', INTERVAL '1 day')` on a PostgreSQL server set to **`Africa/Cairo`** timezone, you get **729 rows instead of 730** (it silently drops **`2026-12-31`**!).

**Why in 3 lines:**
1. PostgreSQL secretly converts `DATE` into **`timestamp with time zone`** at midnight (`00:00`).
2. In Egypt (`Africa/Cairo`), Daylight Saving Time jumps **at midnight** (`00:00 → 01:00` on `2025-04-25`), so **midnight doesn't exist that day** — your series gets permanently bumped from `00:00` to **`01:00`**.
3. At the very end, **`2026-12-31 01:00` is 1 hour past the finish line (`2026-12-31 00:00`)**, so PostgreSQL stops at `2026-12-30` → **729 rows!**

**The Fix (Hager's trick):** Use pure integer addition — no clocks, no time zones:
```sql
SELECT DATE '2025-01-01' + n AS full_date
FROM generate_series(0, 729) AS n;
```

---

## Deep Dive (Step-by-Step Trace)

### Step 1: PostgreSQL Has No `generate_series(date, date, interval)`
When you write:
```sql
SELECT d::date
FROM generate_series(DATE '2025-01-01', DATE '2026-12-31', INTERVAL '1 day') AS d;
```
PostgreSQL has to promote `DATE` to a timestamp type. Because **`timestamp with time zone` (`timestamptz`)** is Postgres's preferred datetime type, it silently turns your query into:
- **Start:** `2025-01-01 00:00:00+02`
- **Stop limit:** `2026-12-31 00:00:00+02`
- **Step:** `+ INTERVAL '1 day'`

### Step 2: Egypt's Midnight DST Jump Breaks `00:00`
Most countries switch Daylight Saving Time at `02:00 AM` or `03:00 AM` — so `00:00` always exists and they never hit this bug!

**Egypt (`Africa/Cairo`) switches at midnight (`00:00`)** on the last Friday of April (`2025-04-25`):
- `2025-04-24 23:59:59+02` ticks straight to **`2025-04-25 01:00:00+03`**.
- The wall-clock time `2025-04-25 00:00:00` **literally does not exist**.

Watch the loop step-by-step:

| Row # | Step | Timestamp Generated in `Africa/Cairo` | What Happened |
|---|---|---|---|
| 1 | Start | `2025-01-01 00:00+02` | Normal midnight |
| ... | ... | ... | ... |
| 114 | `+ 1 day` | `2025-04-24 00:00+02` | Last normal midnight |
| **115** | **`+ 1 day`** | **`2025-04-25 01:00+03`** | **`00:00` doesn't exist! Clock bumped to `01:00`!** |
| 116 | `+ 1 day` | `2025-04-26 01:00+03` | Postgres preserves the new `01:00` wall-clock time forever! |
| ... | ... | ... | Every single remaining day is stuck at **`01:00`** |
| **729** | `+ 1 day` | `2026-12-30 01:00+02` | Still `<= 2026-12-31 00:00+02` ✅ |
| *(dropped!)* | **`+ 1 day`** | **`2026-12-31 01:00+02`** | **`01:00 > 00:00` (1 hour past stop limit!) → LOOP STOPS! ❌** |

Result: **729 rows** (`2026-12-31` silently disappeared!), and `delta_raw.check_project()` says `'not done yet'`!

---

### Step 3: Two Clean Fixes (Never Hit This Bug Again)

#### Option 1 — Best & Cleanest: `DATE + generate_series(0, 729)` *(Hager's fix)*
```sql
SELECT DATE '2025-01-01' + n AS full_date
FROM generate_series(0, 729) AS n;
```
- Adds plain integers (`0..729`) directly to a calendar `DATE`.
- Zero clocks, zero time zones, zero DST — works identically on every PostgreSQL server worldwide.

#### Option 2 — Explicit `TIMESTAMP` (Without Time Zone)
```sql
SELECT d::date AS full_date
FROM generate_series(
    TIMESTAMP '2025-01-01',
    TIMESTAMP '2026-12-31',
    INTERVAL '1 day'
) AS d;
```
- Forces the `timestamp without time zone` overload, which also ignores DST.
- *(Still slightly more verbose than Option 1, which is why `DATE '2025-01-01' + generate_series(0, 729)` is the gold standard!)*

---

### Bonus: Walkthrough Gold!
This is a **10/10 real-world bug** for **Walkthrough Step 5** (*"one problem the team met, how it was found, and how it was fixed"*):
- **Problem:** `dim_date` returned 729 rows instead of 730 on our Egypt (`Africa/Cairo`) Postgres server.
- **How found:** `SELECT * FROM delta_raw.check_project();` failed the `dim_date has 730 rows` check, and inspecting `MAX(full_date)` showed `2026-12-30`.
- **How fixed:** Replaced `generate_series(date, date, interval)` with `DATE '2025-01-01' + generate_series(0, 729)`.
