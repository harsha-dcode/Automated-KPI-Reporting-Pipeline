# Live KPI REST API

## Overview

This workflow exposes live business KPIs through an HTTP REST API using n8n and Microsoft SQL Server.

Instead of generating reports, it allows external applications to retrieve the latest KPI metrics in real time.

---

## Workflow

Webhook
→ Execute SQL Query
→ Return JSON Response

---

## Technologies

- n8n
- Microsoft SQL Server
- SQL
- REST API
- Webhooks

---

## Features

- Live KPI retrieval
- REST API endpoint
- JSON response
- Aggregated business metrics
- SQL-based analytics
- Real-time access

---

## Metrics Returned

- Total Revenue
- Total Orders
- Average Order Value
- Total Items Sold
- Top Product
- Top Region
- Top Customer

---

## Sample Response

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

---

## Screenshots

- Workflow Overview
- Webhook Configuration
- SQL Query
- API Response

---

## Project Outcome

Built a lightweight REST API that exposes live business KPIs directly from SQL Server, enabling dashboards and external systems to retrieve analytics in real time without manual report generation.