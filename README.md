# Enpal Pipedrive Analytics — dbt Project  

This dbt project models **Pipedrive CRM data** into a well-structured analytics warehouse.  
It follows a layered architecture (Staging → Intermediate → Marts → Reports) and includes a **Semantic Layer** for consistent, reusable metrics powered by **dbt MetricFlow**.

---

## 🧱 Project Overview

The project transforms raw CRM data into analytical models and reports.  
It includes:

- Source definitions with contracts and freshness
- Snapshots for Slowly Changing Dimensions (SCD)
- Staging, Intermediate, and Mart layers
- Dimensional (dimension) and Fact (event-based) models
- Semantic models & metrics (dbt MetricFlow)
- Tests for data integrity and governance
- Automated documentation and exposures

---

## ⚙️ Setup

1. **Install Docker Desktop**  
   If you don’t already have it, download and install it from the official website, then launch Docker Desktop.

2. **Clone the Project**  
   - Fork this repository to your own GitHub account.  
   - Clone your forked version locally:  
     ```bash
     git clone https://github.com/etemadhoseini/enpal_analytics.git
     cd enpal_analytics
     ```

3. **Start the Local Postgres Database**  
   In your terminal, run:
   ```bash
   docker compose up
   ```
   This launches a local Postgres instance with the following credentials:
   ```
   Host: localhost
   Port: 5432
   User: admin
   Password: admin
   ```

4. **Connect to the Database**  
   Use a preferred SQL client (e.g. DBeaver, DataGrip, or TablePlus) to connect and inspect tables.

5. **Install dbt (Core + Adapter + MetricFlow)**  
   It’s recommended to use a Python virtual environment:
   ```bash
   pip install dbt-core dbt-postgres dbt-metricflow
   ```

6. **Set up your dbt Profile**
   Create or update your `~/.dbt/profiles.yml`:
   ```yaml
   enpal:
     target: dev
     outputs:
       dev:
         type: postgres
         host: localhost
         user: admin
         password: admin
         port: 5432
         dbname: postgres
         schema: enpal_analytics
   ```

7. **Run the dbt Project**
   ```bash
   dbt deps
   dbt build
   ```
   This will compile and execute all models, seeds, tests, and snapshots.

8. **Explore Results**
   Models will be created under:
   - `staging` → staging layer
   - `intermediate` → intermediate transformations
   - `mart` → fact and dimension tables
   - `util` → shared seeds and helper tables

---

## 🧩 Project Structure

```
models/
│
├── staging/               # Source cleaning & renaming
├── intermediate/          # Business logic transformations
│   ├── pipedrive/
│   │   ├── dims/          # Dimension tables (dim_user, dim_stage, ...)
│   │   ├── facts/         # Fact tables (fct_sales_calls, fct_funnel_events, ...)
├── marts/
│   ├── reports/
│   │   ├── pipedrive/     # Reporting layer (rep_sales_funnel_monthly)
│   └── semantic/          # Semantic models (MetricFlow)
│
├── util/                  # Utility models and seeds
└── docs/                  # Markdown documentation blocks
```

---

## 📊 Semantic Layer (MetricFlow)

The project includes **semantic models** and **metrics** that define consistent KPIs for reporting.

### Check available semantic models and metrics:
```bash
mf list semantic-models --dbt_project_dir . --profiles_dir ~/.dbt
mf list metrics --dbt_project_dir . --profiles_dir ~/.dbt
```

### Example Metric Query:
```bash
mf query   --metrics deals_reached_step   --group-by event_month funnel_step   --time-granularity month   --dbt_project_dir .   --profiles_dir ~/.dbt
```

---

## 🧾 Documentation

Generate dbt documentation locally:
```bash
dbt docs generate
dbt docs serve
```
Then open `http://localhost:8080` to explore:
- Model lineage graphs
- Source freshness
- Metric definitions
- Exposures and reports

---

## 📈 Reporting Model

The **reporting model** `rep_sales_funnel_monthly` aggregates funnel performance by month.

Columns:
| Column        | Description |
|----------------|-------------|
| `month`        | Calendar month |
| `kpi_name`     | KPI name (e.g., "Deals Reached Step") |
| `funnel_step`  | Funnel step label (e.g., Step 4: Proposal Preparation) |
| `deals_count`  | Number of deals in the step for that month |

Funnel Steps:
1. Lead Generation  
2. Qualified Lead  
   2.1 Sales Call 1  
3. Needs Assessment  
   3.1 Sales Call 2  
4. Proposal/Quote Preparation  
5. Negotiation  
6. Closing  
7. Implementation/Onboarding  
8. Follow-up/Customer Success  
9. Renewal/Expansion  

---

## 🧪 Validation and Testing

Run all data tests:
```bash
dbt test
```

Elementary Data Observability can also be leveraged for data quality monitoring and anomaly detection.

---
