# Workflow 1 – Automated Data Generator

## Objective
Generate synthetic retail sales data automatically and insert it into Microsoft SQL Server.

## Workflow Overview
Schedule Trigger
    ↓
JavaScript
    ↓
Microsoft SQL Server

## Technologies
- n8n
- JavaScript
- Microsoft SQL Server

## Trigger
Runs every 5 minutes.

## Business Logic
- Generates 10 synthetic sales transactions.
- Creates random customers, products, quantities, prices, and regions.
- Calculates revenue automatically.
- Inserts all records into the SQL Server sales table.

## Input
No external input.

## Output
10 new sales records are inserted into SQL Server every execution.

## Business Use Case
Simulates a live retail transaction system that continuously feeds data into an analytics database for dashboard development, KPI reporting, and testing.