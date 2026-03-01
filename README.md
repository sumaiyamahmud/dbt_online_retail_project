# dbt Online Retail Project

An end-to-end ELT pipeline built with **dbt** and **PostgreSQL** that transforms raw online retail transaction data into a clean dimensional model (star schema) ready for analytics.

This project demonstrates real-world data engineering practices including layered data modeling, data quality testing, and version-controlled SQL transformations.

---

## What This Project Does

Raw transactional data is loaded into PostgreSQL and transformed using dbt into a structured dimensional model. The pipeline follows the **ELT pattern** — data is loaded first, then transformed inside the database using SQL.

```
raw.online_retail        ← raw data loaded into PostgreSQL (untouched)
        ↓
dbt.stg_online_retail    ← staging: cast types, remove nulls and negatives
        ↓
dbt.dim_customers        ← who bought
dbt.dim_products         ← what was bought
dbt.fct_sales            ← transactions with measures (quantity, revenue)
```

---

## Tech Stack

- **PostgreSQL** — relational database
- **dbt (data build tool)** — SQL-based transformation layer
- **pgAdmin** — database UI
- **Git + GitHub** — version control

---

## Project Structure

```
dbt_online_retail_project/
├── models/
│   ├── staging/
│   │   ├── stg_online_retail.sql    # Clean and cast raw data
│   │   ├── stg_online_retail.yml    # Tests for staging model
│   │   └── sources.yml              # Registers raw PostgreSQL source
│   └── marts/
│       ├── dimensions/
│       │   ├── dim_customers.sql    # One row per customer
│       │   ├── dim_products.sql     # One row per product
│       │   └── dimensions.yml       # Tests for dimension models
│       └── facts/
│           ├── fct_sales.sql        # Transactions with measures
│           └── facts.yml            # Tests for fact model
├── dbt_project.yml                  # dbt project configuration
├── .gitignore
└── README.md
```

---

## Data Model

### Staging — `stg_online_retail`
Cleans the raw data:
- Casts `invoicedate` from TEXT to DATE
- Casts `quantity` to INTEGER, sets negatives to NULL
- Casts `unitprice` to NUMERIC, sets negatives to NULL
- Removes rows where `invoiceno` is null

### Dimensions
| Model | Description | Key Column |
|---|---|---|
| `dim_customers` | Unique list of customers | `customerid` |
| `dim_products` | Unique list of products with descriptions | `stockcode` |

### Fact — `fct_sales`
One row per transaction line with:
- `customerid` — links to dim_customers
- `stockcode` — links to dim_products
- `invoicedate` — transaction date
- `quantity` — units sold
- `unitprice` — price per unit
- `sales_amount` — quantity × unitprice (calculated measure)

---

## Data Quality Tests

11 dbt tests implemented across all models — all passing:

- `not_null` checks on all key columns in staging, dimensions, and facts
- `unique` check on `customerid` in `dim_customers`

Tests are defined in `.yml` files and run with `dbt test`.

---

## How to Replicate

### Prerequisites
- Python 3.9+
- PostgreSQL installed and running
- pgAdmin
- dbt-postgres installed

```bash
pip install dbt-postgres
```

### Step 1 — Get the data
Download the Online Retail II dataset from Kaggle:
```
https://www.kaggle.com/datasets/mashlyn/online-retail-ii-uci
```

### Step 2 — Set up PostgreSQL
In pgAdmin, create a new database called `online_retail_db`, then run:

```sql
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS dbt;

CREATE TABLE raw.online_retail (
    invoiceno TEXT,
    stockcode TEXT,
    description TEXT,
    quantity TEXT,
    invoicedate TEXT,
    unitprice TEXT,
    customerid TEXT,
    country TEXT
);
```

Then import the CSV into `raw.online_retail` using pgAdmin Import/Export tool (Header: ON, Delimiter: comma).

### Step 3 — Configure dbt connection
Create a `profiles.yml` file at `C:\Users\YOUR_USERNAME\.dbt\profiles.yml` (Windows) or `~/.dbt/profiles.yml` (Mac/Linux):

```yaml
dbt_online_retail_project:
  outputs:
    dev:
      type: postgres
      host: localhost
      port: 5432
      user: postgres
      password: YOUR_PASSWORD
      dbname: online_retail_db
      schema: dbt
      threads: 1
  target: dev
```

### Step 4 — Clone and run

```bash
git clone https://github.com/sumaiyamahmud/dbt_online_retail_project.git
cd dbt_online_retail_project
dbt run
dbt test
```

### Expected output
```
dbt run   → 5 models created in dbt schema
dbt test  → 11 tests, all passing
```

---

## Key Concepts Demonstrated

- **ELT pattern** — load raw data first, transform inside the database
- **Layered data modeling** — staging → dimensions → facts
- **Star schema** — fact table surrounded by dimension tables
- **dbt ref() and source()** — dependency management between models
- **Data quality testing** — automated not_null and unique checks
- **Version controlled SQL** — all transformations tracked in Git

---

## Author

Sumaiya Mahmud
[GitHub](https://github.com/sumaiyamahmud)