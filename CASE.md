# FinTech — Repeat Purchase Within 30 Days of First Purchase (SQL • Python • Excel)
**Date:** 2025-08-20

## Business case
Track **early repeat behavior**: % of new customers who make a **second purchase within 30 days** of their **first**.
Show daily cohorts, Premium vs Standard split, and days‑to‑repeat distribution.

## Dataset
- `data/customers.csv` — customer_id, signup_date, is_premium (0/1)
- `data/transactions.csv` — txn_id, customer_id, txn_date, amount, status

## KPIs
- **Repeat‑30 rate** overall and by first‑purchase (daily cohort)
- **Days‑to‑repeat** distribution
- **AOV** (first vs repeat)
- **Premium vs Standard** Repeat‑30

## Deliverables
- **SQL** → `sql/schema.sql`, `sql/load.sql`, `sql/analysis.sql` (SQLite)
- **Python** → `python/analysis.py` (charts saved in `python/outputs/`)
- **Excel** → `excel/workbook.xlsx` (Raw sample, Clean cohort table, Dashboard chart)
