# Online Retail Data Platform

## Group 21 — Project Members

| Name | Email | GitHub |
|---|---|---|
| Adedeji Boluwatife Victoria | boluwatifevictoria02@gmail.com | [boluwatifeadedeji](https://github.com/boluwatifeadedeji) |
| Sahr Edward James | sezojames@gmail.com | [Sezo-code](https://github.com/Sezo-code) |
| Chikere Esther Mmesoma | chikereesther798@gmail.com | [Teddi-dotcom](https://github.com/Teddi-dotcom) |



## 1. Project Overview

This project implements an end-to-end data engineering pipeline

for an online retail business. Data is extracted from a

transactional PostgreSQL database hosted on Supabase, loaded

into a local PostgreSQL warehouse and transformed using dbt.

The project provides clean, structured analytical tables

that support business reporting without querying the source

transactional database directly.

## 2. Project Objectives

- Extract data from seven source tables.

- Implement full and incremental data ingestion.

- Prevent duplicate records during repeated pipeline runs.

- Design a warehouse using dimensional modelling.

- Transform and validate data using dbt.

- Answer five business questions using SQL.

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data ingestion |
| PostgreSQL | Data warehouse |
| Supabase | Source database |
| Pandas | Data processing |
| SQLAlchemy | Database connections |
| psycopg2 | PostgreSQL driver |
| dbt | Data transformation and testing |
| pgAdmin | Database management and SQL analysis |
| VS Code | Code development |
| Git and GitHub | Version control |

## 4. System Architecture

![System Architecture](docs/architecture.png)

The project follows an Extract, Load and Transform (ELT)

architecture.

Data is extracted from the Supabase shop schema using a

read-only connection and loaded into the staging schema

of the local PostgreSQL warehouse.

dbt transforms the staging data into analytical dimension

and fact tables within the analytics schema.

All database writes are performed on the local warehouse.

```text
retail_data_platform/
|-- README.md
|-- .env.example
|-- .gitignore
|-- requirements.txt
|-- ingestion/
|   |-- connection.py
|   |-- full_load.py
|   |-- incremental_load.py
|   `-- main.py
|-- sql/
|   |-- warehouse_ddl.sql
|   |-- init_watermarks.sql
|   `-- analysis_queries.sql
|-- dbt_project/
|   |-- dbt_project.yml
|   |-- models/
|   |   |-- staging/
|   |   `-- marts/
|   |-- seeds/
|   `-- tests/
`-- docs/
    |-- architecture.png
    |-- warehouse_erd.md
    |-- dbt_lineage.png
    `-- data_quality.md
```

## 6. Source Database

The source database contains seven tables in the shop schema.

| Table | Initial record count |
|---|---:|
| customers | 310 |
| categories | 8 |
| addresses | 465 |
| products | 48 |
| orders | 1500 |
| order_items | 3651 |
| payments | 1583 |
| Total | 7565 |

These counts represent the dataset at the time of the

initial successful full load.

## 7. Warehouse Design

The warehouse uses separate staging and analytics layers.

### Staging Layer

The staging schema contains copies of the seven source tables.

Primary keys are used to prevent duplicate records.

### Analytics Layer

The analytics schema contains three dimension tables and two

fact tables.

| Model | Description |
|---|---|
| dim_customer | Customer information |
| dim_product | Product and category information |
| dim_date | Calendar attributes |
| fact_order_items | Order item and revenue information |
| fact_payments | Payment attempts and outcomes |

### Entity Relationship Diagram

```mermaid

erDiagram

    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEMS : places

    DIM_PRODUCT ||--o{ FACT_ORDER_ITEMS : contains

    DIM_DATE ||--o{ FACT_ORDER_ITEMS : records

    DIM_CUSTOMER ||--o{ FACT_PAYMENTS : makes

    DIM_DATE ||--o{ FACT_PAYMENTS : records

    DIM_CUSTOMER {

        text customer_key PK

        bigint customer_id

        text customer_name

        text email

    }

    DIM_PRODUCT {

        text product_key PK

        bigint product_id

        text product_name

        text category_name

        numeric unit_price

    }

    DIM_DATE {

        integer date_key PK

        date date_day

        integer year

        integer month

        integer quarter

    }

    FACT_ORDER_ITEMS {

        bigint order_item_id PK

        bigint order_id

        text customer_key FK

        text product_key FK

        integer date_key FK

        integer quantity

        numeric net_sales

    }

    FACT_PAYMENTS {

        bigint payment_id PK

        bigint order_id

        text customer_key FK

        integer date_key FK

        text payment_method

        text payment_status

        numeric amount

    }

```

The diagram represents logical relationships within the

analytical warehouse.

The complete ERD is available in

[Warehouse ERD](docs/warehouse_erd.md).

### Grain and Design Decisions

Each row in fact_order_items represents one order item.

Each row in fact_payments represents one payment attempt.

Sales and payments are maintained in separate fact tables

because an order can have multiple payment attempts.

This avoids multiplying sales revenue when analysing

payment information.

Customer and product dimensions use MD5-generated surrogate

keys. The date dimension uses an integer date key.

Customer and product attributes are maintained using an

SCD Type 1 approach, where current values replace previous

values.

## 8. Installation and Setup

### Prerequisites

The project was developed and tested using:

- Windows 10

- Python 3.14.6

- PostgreSQL 18

- dbt-core 1.13.0b1

- dbt-postgres 1.11.0

The exact Python package versions are recorded in

requirements.txt.

Access to the instructor-provided Supabase read-only

database is required.

### Create a Virtual Environment

From the project root, run:

```powershell

python -m venv .venv

.venv\\Scripts\\Activate.ps1

```

### Install Dependencies

```powershell

python -m pip install -r requirements.txt

```

### Configure Environment Variables

```powershell

Copy-Item .env.example .env

notepad .env

```

Enter the correct source and destination database credentials.

The source connection uses the Supabase session pooler

and requires SSL.

The .env file must never be committed to Git.

### Create the Warehouse

Using pgAdmin, create a PostgreSQL database named retail_dw.

Connect to retail_dw and execute the following SQL files

in order:

1\. sql/warehouse_ddl.sql

2\. sql/init_watermarks.sql

The scripts initialize the warehouse structures and

incremental loading watermarks.

### Test Database Connections

```powershell

python ingestion/connection.py

```

Both source and warehouse connections should report

successful connections.

## 9. Data Ingestion

Python was selected instead of Airbyte because it provides

greater control over extraction, loading, error handling

and incremental processing.

### Full Load

Run from the project root:

```powershell

python ingestion/main.py --mode full

```

The full load extracts all seven source tables and

populates the warehouse staging schema.

### Incremental Load

```powershell

python ingestion/main.py --mode incremental

```

Customers, addresses, orders, order items and payments

are loaded incrementally using updated_at timestamps.

Categories and products are refreshed during incremental

pipeline executions because they are relatively small tables.

### Watermark Management

The pipeline stores the last successful loading timestamp

for incrementally loaded tables.

Subsequent runs extract records with updated_at values

later than the stored watermark.

Watermarks are updated after successful loading.

### Idempotency

Primary keys and upsert operations prevent repeated

pipeline runs from creating duplicate records.

### Chunked Processing

Data is processed in batches of 1000 records to reduce

memory usage during ingestion.

### Logging and Error Handling

The ingestion pipeline records execution details in

local log files.

Connection retry logic allows up to three attempts

when establishing database connections fails.

Errors should be investigated using the log files

before restarting the pipeline.

## 10. dbt Configuration

Create a profiles.yml file in the local dbt configuration

directory.

On Windows, this is normally:

```text

C:\\Users\\YOUR_USERNAME\\.dbt\\profiles.yml

```

Use the following configuration with your own password:

```yaml

dbt_project:

  target: dev

  outputs:

    dev:

      type: postgres

      host: localhost

      user: postgres

      password: "{{ env_var('TARGET_PASSWORD') }}"

      port: 5432

      dbname: retail_dw

      schema: analytics

      threads: 1

```

Set TARGET_PASSWORD as an environment variable in the

PowerShell session before running dbt.

The local dbt profile and actual credentials should not

be uploaded to GitHub.

## 11. Running dbt

Navigate to the dbt project directory.

```powershell

cd dbt_project

dbt debug

```

Load the seed:

```powershell

dbt seed

```

Execute the transformation models:

```powershell

dbt run

```

Run the data quality tests:

```powershell

dbt test

```

For a complete rebuild of the models:

```powershell

dbt run --full-refresh

```

### dbt Models

The project contains:

- Seven staging models.

- Three dimension models.

- Two fact models.

- One incremental fact model.

- One seed containing order status mappings.

- Twenty data quality tests.

The order_status_mapping seed standardizes inconsistent

order status values, including complete and completed.

The fact_order_items model uses incremental materialization

with order_item_id as its unique key.

## 12. dbt Lineage

Generate and view dbt documentation using:

```powershell

dbt docs generate

dbt docs serve

```

![dbt Lineage Graph](docs/dbt_lineage.png)

The lineage graph shows the dependencies between the

source tables, staging models, seed and analytical models.

## 13. Data Quality

Twenty dbt tests were executed successfully.

| Test Type | Passed |
|---|---:|
| Unique | 5 |
| Not null | 10 |
| Relationships | 3 |
| Accepted values | 2 |
| Total | 20 |

Repeated ingestion runs produced no duplicate primary keys.

The incremental fact model retained 3651 unique order

items after repeated executions.

Further findings and corrective actions are documented in

the [Data Quality Report](docs/data_quality.md).

## 14. Business Analysis

The analytical warehouse was used to answer five business

questions:

1\. Monthly revenue and month-on-month revenue growth.

2\. Top five products by revenue within each category.

3\. Customer lifetime value and customer classification.

4\. Payment success rate by payment method.

5\. Monthly new and returning customers.

The analysis queries and interpretations are available in

[analysis_queries.sql](sql/analysis_queries.sql).

Revenue calculations include completed orders and account

for item-level discounts.

Customer lifetime value represents historical completed

purchase revenue rather than predicted future revenue.

## 15. Key Findings

- Monthly revenue generally increased from January to

  August 2026, with declines in March and May.

- Perfume Spray generated the highest revenue within

  the Beauty and Personal Care category.

- The highest recorded customer lifetime value was 622750.

- Pay on delivery recorded the highest payment success

  rate of 79.55%.

- Card payments recorded the lowest payment success

  rate of 75.26%.

- Returning customers began to outnumber new customers

  in June 2026.

These results reflect the available dataset during

project execution.

## 16. Limitations

- Incremental loading depends on reliable updated_at

  timestamps.

- Records arriving with older timestamps may be missed.

- Source record deletions are not automatically detected.

- Historical changes to dimension attributes are not retained.

- Future-dated source records were retained and flagged

  for further investigation.

- Data quality tests validate selected conditions rather

  than every possible data quality issue.

## 17. Security

- The source database is accessed using read-only credentials.

- Source connections use SSL.

- Database credentials are stored in environment variables.

- The .env file is excluded from version control.

- Database writes are restricted to the local warehouse.

## 18. AI Assistance Disclosure

ChatGPT was used to assist the team in troubleshooting technical errors that we could not resolve independently. When team members had differing opinions on which technical or logical approach to adopt, AI served as a decision-support tool, helping us evaluate alternative solutions, understand their trade-offs and reach a consensus.

It also assisted in developing the Entity Relationship Diagram (ERD), generating the system architecture diagram, and organizing and refining the project documentation to ensure clarity, coherence and professional presentation.

The team reviewed, implemented, tested and validated the suggested solutions to ensure they aligned with the project objectives and technical requirements.## 19. Conclusion

The project demonstrates an end-to-end retail data

engineering pipeline using Python, PostgreSQL and dbt.

The implemented warehouse supports full and incremental

data ingestion, dimensional modelling, data validation

and business analytics.

## Fresh Clone Verification

The project repository was successfully cloned from GitHub into a separate local directory on December 14, 2026.

The downloaded repository was inspected to confirm that the ingestion scripts, dbt project, SQL files, documentation, dependency requirements and environment configuration template were available.

Sensitive configuration files and the virtual environment were correctly excluded from the cloned repository.

![Fresh Clone Verification](docs/Fresh_clone_test.png)

The repository cloning and file verification were successful. Full pipeline execution in the newly cloned environment was not performed.


## Reference

[DSA Online Retail Data Platform Capstone Guide](https://github.com/Ayooluwa29/dsa_DE_capstone_project/blob/main/Guide.md)



