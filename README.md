\# Online Retail Data Platform



\## 1. Project Overview



This project implements an end-to-end data engineering pipeline

for an online retail business. Data is extracted from a

transactional PostgreSQL database hosted on Supabase, loaded

into a local PostgreSQL warehouse and transformed using dbt.



The project provides clean, structured analytical tables

that support business reporting without querying the source

transactional database directly.



\## 2. Project Objectives



\- Extract data from seven source tables.

\- Implement full and incremental data ingestion.

\- Prevent duplicate records during repeated pipeline runs.

\- Design a warehouse using dimensional modelling.

\- Transform and validate data using dbt.

\- Answer five business questions using SQL.



\## 3. Technology Stack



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



\## 4. System Architecture



!\[System Architecture](docs/architecture.png)



The project follows an Extract, Load and Transform (ELT)

architecture.



Data is extracted from the Supabase shop schema using a

read-only connection and loaded into the staging schema

of the local PostgreSQL warehouse.



dbt transforms the staging data into analytical dimension

and fact tables within the analytics schema.



All database writes are performed on the local warehouse.



\## 5. Repository Structure



```text

retail\_data\_platform/

├── README.md

├── .env.example

├── .gitignore

├── requirements.txt

├── ingestion/

│   ├── connection.py

│   ├── full\_load.py

│   ├── incremental\_load.py

│   └── main.py

├── sql/

│   ├── warehouse\_ddl.sql

│   ├── init\_watermarks.sql

│   └── analysis\_queries.sql

├── dbt\_project/

│   ├── dbt\_project.yml

│   ├── models/

│   │   ├── staging/

│   │   └── marts/

│   ├── seeds/

│   └── tests/

├── docs/

│   ├── architecture.png

│   ├── warehouse\_erd.md

│   ├── dbt\_lineage.png

│   └── data\_quality.md

└── logs/

```



The logs directory is maintained locally and excluded from

version control.



The ingestion directory contains the Python pipeline

instead of the suggested src directory.



\## 6. Source Database



The source database contains seven tables in the shop schema.



| Table | Initial record count |

|---|---:|

| customers | 310 |

| categories | 8 |

| addresses | 465 |

| products | 48 |

| orders | 1500 |

| order\_items | 3651 |

| payments | 1583 |

| Total | 7565 |



These counts represent the dataset at the time of the

initial successful full load.



\## 7. Warehouse Design



The warehouse uses separate staging and analytics layers.



\### Staging Layer



The staging schema contains copies of the seven source tables.

Primary keys are used to prevent duplicate records.



\### Analytics Layer



The analytics schema contains three dimension tables and two

fact tables.



| Model | Description |

|---|---|

| dim\_customer | Customer information |

| dim\_product | Product and category information |

| dim\_date | Calendar attributes |

| fact\_order\_items | Order item and revenue information |

| fact\_payments | Payment attempts and outcomes |



\### Entity Relationship Diagram



```mermaid

erDiagram

&#x20;   DIM\_CUSTOMER ||--o{ FACT\_ORDER\_ITEMS : places

&#x20;   DIM\_PRODUCT ||--o{ FACT\_ORDER\_ITEMS : contains

&#x20;   DIM\_DATE ||--o{ FACT\_ORDER\_ITEMS : records

&#x20;   DIM\_CUSTOMER ||--o{ FACT\_PAYMENTS : makes

&#x20;   DIM\_DATE ||--o{ FACT\_PAYMENTS : records



&#x20;   DIM\_CUSTOMER {

&#x20;       text customer\_key PK

&#x20;       bigint customer\_id

&#x20;       text customer\_name

&#x20;       text email

&#x20;   }



&#x20;   DIM\_PRODUCT {

&#x20;       text product\_key PK

&#x20;       bigint product\_id

&#x20;       text product\_name

&#x20;       text category\_name

&#x20;       numeric unit\_price

&#x20;   }



&#x20;   DIM\_DATE {

&#x20;       integer date\_key PK

&#x20;       date date\_day

&#x20;       integer year

&#x20;       integer month

&#x20;       integer quarter

&#x20;   }



&#x20;   FACT\_ORDER\_ITEMS {

&#x20;       bigint order\_item\_id PK

&#x20;       bigint order\_id

&#x20;       text customer\_key FK

&#x20;       text product\_key FK

&#x20;       integer date\_key FK

&#x20;       integer quantity

&#x20;       numeric net\_sales

&#x20;   }



&#x20;   FACT\_PAYMENTS {

&#x20;       bigint payment\_id PK

&#x20;       bigint order\_id

&#x20;       text customer\_key FK

&#x20;       integer date\_key FK

&#x20;       text payment\_method

&#x20;       text payment\_status

&#x20;       numeric amount

&#x20;   }

```



The diagram represents logical relationships within the

analytical warehouse.



The complete ERD is available in

\[Warehouse ERD](docs/warehouse\_erd.md).



\### Grain and Design Decisions



Each row in fact\_order\_items represents one order item.



Each row in fact\_payments represents one payment attempt.



Sales and payments are maintained in separate fact tables

because an order can have multiple payment attempts.

This avoids multiplying sales revenue when analysing

payment information.



Customer and product dimensions use MD5-generated surrogate

keys. The date dimension uses an integer date key.



Customer and product attributes are maintained using an

SCD Type 1 approach, where current values replace previous

values.



\## 8. Installation and Setup



\### Prerequisites



The project was developed and tested using:



\- Windows 10

\- Python 3.14.6

\- PostgreSQL 18

\- dbt-core 1.13.0b1

\- dbt-postgres 1.11.0



The exact Python package versions are recorded in

requirements.txt.



Access to the instructor-provided Supabase read-only

database is required.



\### Create a Virtual Environment



From the project root, run:



```powershell

python -m venv .venv

.venv\\Scripts\\Activate.ps1

```



\### Install Dependencies



```powershell

python -m pip install -r requirements.txt

```



\### Configure Environment Variables



```powershell

Copy-Item .env.example .env

notepad .env

```



Enter the correct source and destination database credentials.



The source connection uses the Supabase session pooler

and requires SSL.



The .env file must never be committed to Git.



\### Create the Warehouse



Using pgAdmin, create a PostgreSQL database named retail\_dw.



Connect to retail\_dw and execute the following SQL files

in order:



1\. sql/warehouse\_ddl.sql

2\. sql/init\_watermarks.sql



The scripts initialize the warehouse structures and

incremental loading watermarks.



\### Test Database Connections



```powershell

python ingestion/connection.py

```



Both source and warehouse connections should report

successful connections.



\## 9. Data Ingestion



Python was selected instead of Airbyte because it provides

greater control over extraction, loading, error handling

and incremental processing.



\### Full Load



Run from the project root:



```powershell

python ingestion/main.py --mode full

```



The full load extracts all seven source tables and

populates the warehouse staging schema.



\### Incremental Load



```powershell

python ingestion/main.py --mode incremental

```



Customers, addresses, orders, order items and payments

are loaded incrementally using updated\_at timestamps.



Categories and products are refreshed during incremental

pipeline executions because they are relatively small tables.



\### Watermark Management



The pipeline stores the last successful loading timestamp

for incrementally loaded tables.



Subsequent runs extract records with updated\_at values

later than the stored watermark.



Watermarks are updated after successful loading.



\### Idempotency



Primary keys and upsert operations prevent repeated

pipeline runs from creating duplicate records.



\### Chunked Processing



Data is processed in batches of 1000 records to reduce

memory usage during ingestion.



\### Logging and Error Handling



The ingestion pipeline records execution details in

local log files.



Connection retry logic allows up to three attempts

when establishing database connections fails.



Errors should be investigated using the log files

before restarting the pipeline.



\## 10. dbt Configuration



Create a profiles.yml file in the local dbt configuration

directory.



On Windows, this is normally:



```text

C:\\Users\\YOUR\_USERNAME\\.dbt\\profiles.yml

```



Use the following configuration with your own password:



```yaml

dbt\_project:

&#x20; target: dev

&#x20; outputs:

&#x20;   dev:

&#x20;     type: postgres

&#x20;     host: localhost

&#x20;     user: postgres

&#x20;     password: "{{ env\_var('TARGET\_PASSWORD') }}"

&#x20;     port: 5432

&#x20;     dbname: retail\_dw

&#x20;     schema: analytics

&#x20;     threads: 1

```



Set TARGET\_PASSWORD as an environment variable in the

PowerShell session before running dbt.



The local dbt profile and actual credentials should not

be uploaded to GitHub.



\## 11. Running dbt



Navigate to the dbt project directory.



```powershell

cd dbt\_project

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



\### dbt Models



The project contains:



\- Seven staging models.

\- Three dimension models.

\- Two fact models.

\- One incremental fact model.

\- One seed containing order status mappings.

\- Twenty data quality tests.



The order\_status\_mapping seed standardizes inconsistent

order status values, including complete and completed.



The fact\_order\_items model uses incremental materialization

with order\_item\_id as its unique key.



\## 12. dbt Lineage



Generate and view dbt documentation using:



```powershell

dbt docs generate

dbt docs serve

```



!\[dbt Lineage Graph](docs/dbt\_lineage.png)



The lineage graph shows the dependencies between the

source tables, staging models, seed and analytical models.



\## 13. Data Quality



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

the \[Data Quality Report](docs/data\_quality.md).



\## 14. Business Analysis



The analytical warehouse was used to answer five business

questions:



1\. Monthly revenue and month-on-month revenue growth.

2\. Top five products by revenue within each category.

3\. Customer lifetime value and customer classification.

4\. Payment success rate by payment method.

5\. Monthly new and returning customers.



The analysis queries and interpretations are available in

\[analysis\_queries.sql](sql/analysis\_queries.sql).



Revenue calculations include completed orders and account

for item-level discounts.



Customer lifetime value represents historical completed

purchase revenue rather than predicted future revenue.



\## 15. Key Findings



\- Monthly revenue generally increased from January to

&#x20; August 2026, with declines in March and May.

\- Perfume Spray generated the highest revenue within

&#x20; the Beauty and Personal Care category.

\- The highest recorded customer lifetime value was 622750.

\- Pay on delivery recorded the highest payment success

&#x20; rate of 79.55%.

\- Card payments recorded the lowest payment success

&#x20; rate of 75.26%.

\- Returning customers began to outnumber new customers

&#x20; in June 2026.



These results reflect the available dataset during

project execution.



\## 16. Limitations



\- Incremental loading depends on reliable updated\_at

&#x20; timestamps.

\- Records arriving with older timestamps may be missed.

\- Source record deletions are not automatically detected.

\- Historical changes to dimension attributes are not retained.

\- Future-dated source records were retained and flagged

&#x20; for further investigation.

\- Data quality tests validate selected conditions rather

&#x20; than every possible data quality issue.



\## 17. Security



\- The source database is accessed using read-only credentials.

\- Source connections use SSL.

\- Database credentials are stored in environment variables.

\- The .env file is excluded from version control.

\- Database writes are restricted to the local warehouse.



\## 18. AI Assistance Disclosure



ChatGPT was used during the development of this project

to provide technical guidance, explain data engineering

concepts, assist with code generation and debugging,

and support project documentation.



Specific assistance included:



\- Database connection and environment configuration.

\- Python ingestion and incremental loading logic.

\- SQL queries and dbt model development.

\- Troubleshooting database and dbt errors.

\- Warehouse ERD development using Mermaid.

\- Generation of the system architecture diagram.

\- Organization and drafting of the data quality report.

\- Structuring and drafting of the README.



I executed the pipeline in my local environment, reviewed

the outputs, performed the database and dbt tests, and

verified the analytical query results.



The architecture diagram was generated with ChatGPT

based on the implemented system and saved as

docs/architecture.png.



AI assistance is disclosed to maintain transparency

regarding the development process.



\## 19. Conclusion



The project demonstrates an end-to-end retail data

engineering pipeline using Python, PostgreSQL and dbt.



The implemented warehouse supports full and incremental

data ingestion, dimensional modelling, data validation

and business analytics.



\## Reference



\[DSA Online Retail Data Platform Capstone Guide](https://github.com/Ayooluwa29/dsa\_DE\_capstone\_project/blob/main/Guide.md)



