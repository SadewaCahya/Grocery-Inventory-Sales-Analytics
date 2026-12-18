# Grocery Inventory & Sales Analytics

End-to-end inventory and sales analytics pipeline built entirely with **PostgreSQL**, hosted on **Supabase**, and visualized in **Looker Studio (Data Studio)** connecting directly to cloud SQL views with no flat-file (`.csv`) dependency in the reporting layer.

## Architecture & Workflow
`PostgreSQL (Local)` → `Supabase (Cloud PostgreSQL)` → `Looker Studio (Live Connector)`

## Live Dashboard
- **Looker Studio Dashboard:** [View Interactive Dashboard](<https://datastudio.google.com/reporting/153a14a0-0687-4771-beab-f61628b1a988>)

## Tech Stack
- **Database & SQL:** PostgreSQL (pgAdmin 4)
- **Cloud Hosting:** Supabase (PostgreSQL)
- **BI & Visualization:** Looker Studio (Google Data Studio)

## Dashboard Pages

### 1. Overview
Executive summary of overall inventory performance, revenue metrics, and stock distribution across categories and warehouses.
![Overview Dashboard](screenshots/overview_dashboard.png)

### 2. Operational (Risk & Alerts)
Actionable monitoring focused on inventory health and expiration risks:
- **Risk KPI Scorecards:** Below Reorder SKUs, Out of Stock SKUs, Expiring Soon (<30D), and At-Risk Stock Value.
- **Stock Health by Category (Stacked Bar):** Breakdown of `Healthy Stock`, `Below Reorder`, and `Out of Stock` SKUs by category.
- **Turnover Rate vs Stock Quantity (Scatter Plot):** Identifying slow-moving suppliers with excess stock.
- **High-Priority Inventory Alerts (Table):** Flagged `Discontinued`, `Expired`, `Expiring Soon`, and `Below Reorder` products sorted by at-risk value.
![Operational Dashboard](screenshots/operational_dashboard.png)

## Problem Statement & Solutions

### Key Problems Identified
- **High Stockout & Reorder Risk:** Several core categories have a significant number of SKUs sitting below reorder level or completely out of stock, risking lost sales.
- **Capital Tied Up in At-Risk Stock:** Discontinued, expired, and soon-to-expire (`<30D`) inventory represents substantial potential write-off losses.
- **Slow-Moving Overstock:** Certain suppliers show low inventory turnover rates combined with high stock quantities, tying up warehouse space and cash flow.

### Actionable Solutions & Recommendations
- **Prioritize Restocking:** Trigger immediate purchase orders for `Out of Stock` and `Below Reorder` SKUs, focusing first on high-turnover categories.
- **Clear At-Risk Inventory:** Run targeted markdowns or bundle promotions for `Expiring Soon` items, and halt reorders for `Discontinued` products to recover tied-up capital.
- **Re-evaluate Supplier Agreements:** Review order quantities and lead times with suppliers in the *low turnover / high stock* quadrant of the scatter plot to prevent future overstocking.

## Data Notes & Methodology
- **Live SQL Connection:** Data Studio connects directly to Supabase PostgreSQL views so business logic and aggregations are centralized at the database layer.
- **Snapshot Date:** Because the historical dataset spans 2024–2025, expiration and risk calculations use a fixed snapshot date rather than `TODAY()`.
- **Primary Key:** `product_id` uniquely identifies each batch/product record (identical product names may represent different batches or suppliers).

## Project Structure
- `sql/` — PostgreSQL table schema and analytical views deployed to Supabase
- `screenshots/` — Preview images of the Data Studio dashboard pages
