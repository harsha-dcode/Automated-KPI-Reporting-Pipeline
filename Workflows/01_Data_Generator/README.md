# Workflow 1 — Automated Data Generator

Generates synthetic retail sales transactions on a schedule and inserts them into
Microsoft SQL Server, giving the rest of the pipeline a continuously growing dataset to
report on.

---

## Workflow

```
Schedule Trigger
      |
      v
Code node (JavaScript)
      |
      v
Microsoft SQL Server  ->  sales table
```

![Workflow overview](screenshots/data_generator_workflow.png)

---

## Trigger

Schedule Trigger, interval in **minutes** — it fires every minute.

This is deliberately fast: it is a demo cadence chosen so the `sales` table fills quickly
while the downstream KPI and API workflows are being built and tested. A production
generator would not run this often.

---

## Logic

The Code node is 38 lines of JavaScript. On each execution it:

- Builds 10 sales transactions in a loop.
- Picks a product at random from 20 FMCG items, a customer from 20 names, and a region
  from 5 regions (North, South, East, West, Central).
- Picks a random `quantity` (1–5) and `price` (50–549).
- Computes `revenue = quantity * price`.
- Stamps each row with an `order_id` derived from the current timestamp and an
  `order_date` of now.
- Returns the 10 items, which the Microsoft SQL node inserts into `sales`.

![Code node](screenshots/data_generator_code.png)

![Code node, continued](screenshots/data_generator_code2.png)

---

## SQL insert

The Microsoft SQL node runs in table-insert mode against the `sales` table, mapping the
fields produced by the Code node directly to columns.

![SQL node](screenshots/data_generator_SQL.png)

---

## Input and output

| | |
|---|---|
| Input | None — the workflow is self-contained and time-triggered. |
| Output | 10 new rows in the SQL Server `sales` table per execution. |

---

## Why this workflow exists

Building a reporting pipeline needs data that changes. Rather than loading a static CSV
once, this workflow simulates a live retail transaction system, so the KPI workflow has
real movement to measure and the `LAG()` trend comparison in Workflow 2 has something
meaningful to compare.

The data is synthetic throughout. No real customer or sales data is used anywhere in this
project.

---

## Files

```
01_Data_Generator
|-- data_generator.json
|-- README.md
`-- screenshots
    |-- data_generator_workflow.png
    |-- data_generator_code.png
    |-- data_generator_code2.png
    `-- data_generator_SQL.png
```

---

## Technologies

n8n · JavaScript · Microsoft SQL Server
