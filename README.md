# Automated KPI Reporting Pipeline

An end-to-end analytics automation pipeline built with **n8n**, **Microsoft SQL Server**,
**JavaScript**, **SQL** and **REST APIs**.

Three scheduled n8n workflows take raw sales transactions, turn them into business KPIs
with day-over-day change tracking, and expose the result both as a scheduled CSV report
and as a live JSON API that a dashboard can read.

> **About the data:** the sales data in this project is **synthetic and self-generated**.
> Workflow 1 is a JavaScript data generator I wrote to simulate a live retail transaction
> feed, so the pipeline could be built and tested end to end. The KPI figures in this
> repository are therefore a demonstration of the pipeline, not a business result.

---

## Architecture

```
            +---------------------------+
            |  01. Data Generator       |
            |  Schedule Trigger         |
            |  -> JavaScript Code node  |
            +-------------+-------------+
                          |
                          v
            +---------------------------+
            |   Microsoft SQL Server    |
            |---------------------------|
            |   sales                   |
            |   kpi_history             |
            +----+-----------------+----+
                 |                 |
                 v                 v
    +------------------------+  +------------------------+
    | 02. KPI Reporting      |  | 03. Live KPI REST API  |
    | daily 10:30            |  | GET /webhook/sales_kpis|
    | SQL + LAG() trend      |  | SQL -> JSON response   |
    +-----------+------------+  +-----------+------------+
                |                           |
                v                           v
          CSV KPI report              Live dashboard
```

---

## What each workflow does

| # | Workflow | Trigger | Nodes | Output |
|---|----------|---------|-------|--------|
| 01 | Data Generator | Schedule, every minute | Schedule Trigger -> Code (JavaScript) -> Microsoft SQL | 10 synthetic orders inserted into `sales` per run |
| 02 | Automated KPI Reporting | Schedule, daily 10:30 | Schedule Trigger -> 3x Microsoft SQL -> Convert to File | 8 KPIs written to `kpi_history`, trend report exported as CSV |
| 03 | Live KPI REST API | Webhook, `GET /webhook/sales_kpis` | Webhook -> Microsoft SQL -> Respond to Webhook | Latest KPIs as a JSON response |

---

## 01. Data Generator

A 38-line JavaScript Code node generates 10 sales transactions per execution, drawing
randomly from 20 products, 20 customers and 5 regions, computing `revenue = quantity *
price`, and inserting the rows into the SQL Server `sales` table.

![Workflow](Workflows/01_Data_Generator/screenshots/data_generator_workflow.png)

- Workflow: [`data_generator.json`](Workflows/01_Data_Generator/data_generator.json)
- Details: [`01_Data_Generator/README.md`](Workflows/01_Data_Generator/README.md)

---

## 02. Automated KPI Reporting

Runs on a daily schedule and replaces what would otherwise be a manual SQL-and-Excel
reporting job:

1. Computes 8 KPIs from `sales` in a single `INSERT ... SELECT` using correlated
   subqueries and `TOP 1 ... GROUP BY ... ORDER BY`, and stores the snapshot in
   `kpi_history`.
2. Reads the KPI history back.
3. Calculates change against the previous snapshot with a SQL **window function**:

```sql
SELECT
    report_time,
    total_revenue,
    total_orders,
    total_revenue - LAG(total_revenue) OVER (ORDER BY report_time) AS revenue_change,
    total_orders  - LAG(total_orders)  OVER (ORDER BY report_time) AS orders_change
FROM kpi_history
ORDER BY report_time DESC;
```

4. Exports the result as a CSV report.

KPIs produced: Total Revenue, Total Orders, Average Order Value, Total Items Sold,
Top Product, Top Region, Top Customer, Revenue Change, Orders Change.

![Workflow](Workflows/02_Automated_KPI_Reporting/screenshots/01_workflow_overview.png)

- Workflow: [`kpi_reporting_workflow.json`](Workflows/02_Automated_KPI_Reporting/kpi_reporting_workflow.json)
- Sample output: [`sample_kpi_report.csv`](Workflows/02_Automated_KPI_Reporting/sample_kpi_report.csv)
- Details: [`02_Automated_KPI_Reporting/README.md`](Workflows/02_Automated_KPI_Reporting/README.md)

---

## 03. Live KPI REST API

Exposes the current KPIs over HTTP so a dashboard or another service can pull them
without running a report. A single SQL statement returns one row of seven metrics, which
is returned as JSON.

```json
{
  "total_revenue": 22140219,
  "total_orders": 24640,
  "avg_order_value": 898,
  "total_items_sold": 73739,
  "top_product": "Shampoo",
  "top_region": "Central",
  "top_customer": "Anita"
}
```

![Workflow](Workflows/03_Live_KPI_REST_API/screenshots/00_workflow_overview.png)

- Workflow: [`live_kpi_api.json`](Workflows/03_Live_KPI_REST_API/live_kpi_api.json)
- Sample response: [`sample_response.json`](Workflows/03_Live_KPI_REST_API/sample_response.json)
- Details: [`03_Live_KPI_REST_API/README.md`](Workflows/03_Live_KPI_REST_API/README.md)

---

## Setup

**Prerequisites:** Node.js (LTS), Microsoft SQL Server, and a database you can write to.

**1. Install and start n8n**

```bash
npm install -g n8n
n8n start
```

The editor is then available at `http://localhost:5678`.

**2. Create the tables**

```sql
CREATE TABLE sales (
    order_id      BIGINT,
    order_date    DATETIME,
    customer_name VARCHAR(100),
    product_name  VARCHAR(100),
    quantity      INT,
    price         INT,
    revenue       INT,
    region        VARCHAR(50)
);

CREATE TABLE kpi_history (
    report_time      VARCHAR(30),
    total_revenue    FLOAT,
    total_orders     INT,
    avg_order_value  FLOAT,
    total_items_sold INT,
    top_product      VARCHAR(100),
    top_region       VARCHAR(50),
    top_customer     VARCHAR(100)
);
```

**3. Import the workflows**

In the n8n editor, use *Import from File* for each of the three JSON files under
`Workflows/`.

**4. Add the SQL Server credential**

Each workflow references an n8n credential named `Microsoft SQL account`. Create it in
n8n under *Credentials -> Microsoft SQL* with your own server, database, user and
password. No credentials are stored in this repository.

**5. Activate**

Activate workflows 01 and 02 to run on their schedules. Activate 03 to serve the API,
then test it:

```bash
curl http://localhost:5678/webhook/sales_kpis
```

---

## Repository structure

```
Automated-KPI-Reporting-Pipeline
|
|-- README.md
|-- Automated-KPI-Reporting-Pipeline.png
|
`-- Workflows
    |
    |-- 01_Data_Generator
    |   |-- data_generator.json
    |   |-- README.md
    |   `-- screenshots/          (4 images)
    |
    |-- 02_Automated_KPI_Reporting
    |   |-- kpi_reporting_workflow.json
    |   |-- sample_kpi_report.csv
    |   |-- README.md
    |   `-- screenshots/          (3 images)
    |
    `-- 03_Live_KPI_REST_API
        |-- live_kpi_api.json
        |-- sample_response.json
        |-- README.md
        `-- screenshots/          (5 images)
```

---

## Skills demonstrated

**Automation** — n8n workflow development, scheduled triggers, webhooks, REST API
endpoints, multi-workflow pipeline design.

**SQL** — aggregate functions (`SUM`, `COUNT`, `AVG`), correlated subqueries, `GROUP BY`,
`TOP N`, `INSERT ... SELECT`, window functions (`LAG() OVER`), period-over-period change
calculation.

**JavaScript** — data generation inside an n8n Code node, array and object handling,
randomised record construction, returning structured items to the next node.

**Data engineering** — pipeline design, scheduled ETL, snapshot history tables for trend
analysis, CSV export, serving analytics over an API rather than by manual report.

**Analytics** — business KPI definition, revenue and order trend analysis, product,
customer and regional performance ranking.

---

## Limitations and next steps

Stated plainly, because they are the honest boundaries of this build:

- The source data is synthetic and generated by Workflow 1; the KPI values demonstrate
  the pipeline, not real trading.
- Workflow 1's one-minute schedule is a demo cadence for producing test data quickly, not
  a production setting.
- The REST API has no authentication; it is intended for a local or trusted network.
- `kpi_history` stores one snapshot per run, so running the report repeatedly during
  testing produces several snapshots on the same day.

Planned: authentication on the API, email and Slack delivery of the CSV report, Docker
packaging, and a cloud deployment so the API is reachable without a local tunnel.

---

## Author

**Sri Harsha Malla** — Data Analyst / Automation

SQL | Power BI | n8n | Microsoft SQL Server | Python | REST APIs

[GitHub](https://github.com/harsha-dcode) | [LinkedIn](https://linkedin.com/in/sriharsha018)
