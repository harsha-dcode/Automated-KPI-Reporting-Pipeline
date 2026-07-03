# Automated KPI Reporting Pipeline

An end-to-end analytics automation project built using n8n, Microsoft SQL Server, JavaScript, SQL, and REST APIs.

This project demonstrates how raw sales data can be automatically generated, processed into business KPIs, and exposed through a live API for downstream dashboards and applications.

---

# Project Architecture

```
                Workflow 1
        Sales Data Generator
                │
                ▼
      Microsoft SQL Server
                │
                ▼
        Workflow 2
 Automated KPI Reporting Pipeline
                │
                ▼
         KPI History Table
                │
                ▼
        Workflow 3
        Live KPI REST API
                │
                ▼
      JSON Response  Dashboard
```

---

# Project Modules

## 1. Sales Data Generator

Generates synthetic sales transactions automatically and inserts them into Microsoft SQL Server using JavaScript.

### Features

- Scheduled execution
- Random sales generation
- SQL Server insertion
- Automated transaction creation

---

## 2. Automated KPI Reporting

Calculates business KPIs from sales data, stores KPI history, compares current performance with previous executions using SQL Window Functions, and exports reports as CSV.

### KPIs Generated

- Total Revenue
- Total Orders
- Average Order Value
- Total Items Sold
- Top Product
- Top Region
- Top Customer
- Revenue Change
- Order Change

---

## 3. Live KPI REST API

Provides a REST API endpoint that returns the latest business KPIs in JSON format.

Example Response

```json
{
  total_revenue 22140219,
  total_orders 24640,
  avg_order_value 898,
  total_items_sold 73739,
  top_product Shampoo,
  top_region Central,
  top_customer Anita
}
```

---

# Technologies Used

- n8n
- Microsoft SQL Server
- SQL
- JavaScript
- REST API
- Webhooks
- CSV Export

---

# Project Structure

```
Automated-KPI-Reporting-Pipeline
│
├── README.md
│
└── Workflows
    │
    ├── 01_Data_Generator
    │      ├── data_generator.json
    │      ├── sample_sales_data.csv
    │      ├── README.md
    │      └── screenshots
    │
    ├── 02_Automated_KPI_Reporting
    │      ├── automated_kpi_reporting.json
    │      ├── KPI_History_Sample_Cleaned.csv
    │      ├── README.md
    │      └── screenshots
    │
    └── 03_Live_KPI_API
           ├── live_kpi_api.json
           ├── sample_response.json
           ├── README.md
           └── screenshots
```

---

# Skills Demonstrated

### Data Engineering

- Data Pipeline Automation
- ETL Workflow Design
- Data Processing
- Data Export

### SQL

- Aggregations
- GROUP BY
- Window Functions
- LAG()
- Subqueries
- KPI Calculations

### Automation

- n8n Workflow Development
- Scheduled Automation
- Webhooks
- REST APIs

### Analytics

- Business KPI Reporting
- Revenue Analysis
- Customer Analysis
- Product Performance Analysis
- Regional Performance Analysis

---

# Workflow Overview

 Workflow  Description 
-----------------------
 Data Generator  Creates synthetic sales transactions 
 KPI Reporting  Calculates and exports business KPIs 
 Live KPI API  Exposes KPIs through a REST API 

---

# Repository Contents

Each workflow contains

- n8n Workflow (.json)
- Documentation
- Screenshots
- Sample Outputs

---

# Future Improvements

- Power BI Dashboard Integration
- Email Report Automation
- Slack Notifications
- Azure Deployment
- Docker Containerization
- Authentication for REST API
- Historical Trend Dashboard

---

# Author

Sri Harsha Malla

Data Analyst  Automation Enthusiast  SQL  Power BI  n8n  Microsoft SQL Server  REST APIs