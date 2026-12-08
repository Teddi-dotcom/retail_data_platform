\# Data Quality Report



\## 1. Overview



Data quality checks were conducted during source exploration, ingestion and transformation to ensure that the warehouse data was consistent, accurate and suitable for business analysis.



\## 2. Source and Warehouse Validation



A total of 7,565 records were extracted from seven source tables and loaded into the PostgreSQL warehouse.



| Table | Records loaded | Duplicate IDs |

|---|---:|---:|

| Customers | 310 | 0 |

| Categories | 8 | 0 |

| Addresses | 465 | 0 |

| Products | 48 | 0 |

| Orders | 1,500 | 0 |

| Order items | 3,651 | 0 |

| Payments | 1,583 | 0 |

| \*\*Total\*\* | \*\*7,565\*\* | \*\*0\*\* |



\## 3. Data Quality Findings and Actions



| Finding | Action taken |

|---|---|

| Inconsistent order status values, including `complete` and `completed` | Created a dbt seed mapping both values to `completed`. |

| Potential duplicate records during repeated ingestion | Used primary keys and upsert operations to prevent duplicate records. |

| Text formatting inconsistencies | Applied `TRIM()` and `LOWER()` where appropriate to standardize text fields. |

| Discounts represented as percentages | Divided discount values by 100 when calculating net revenue. |

| Multiple payment attempts per order | Created a separate payment fact table to prevent double counting of sales revenue. |

| Future-dated order records | Retained the original records and identified them as a limitation requiring further investigation. |

| Inconsistent or inferred data types during ingestion | Used explicit SQL casting in staging models where necessary. |



\## 4. dbt Data Quality Tests



Twenty data quality tests were implemented to validate the analytical models.



| Test type | Passed | Failed |

|---|---:|---:|

| Unique | 5 | 0 |

| Not null | 10 | 0 |

| Relationships | 3 | 0 |

| Accepted values | 2 | 0 |

| \*\*Total\*\* | \*\*20\*\* | \*\*0\*\* |



All configured tests passed successfully.



\## 5. Incremental Loading and Duplicate Prevention



The Python ingestion pipeline was executed repeatedly to verify idempotency. No duplicate primary keys were detected across the seven staging tables.



The order watermark was temporarily moved backward by one day, allowing 13 existing orders to be reprocessed through the upsert mechanism.



The incremental dbt fact model was also tested. The initial full refresh processed 3,651 order items, while subsequent incremental executions processed 15 records each.



The final fact table contained 3,651 unique order items with zero duplicates.



\## 6. Limitations



The incremental pipeline depends on reliable `updated\_at` timestamps. Source deletions and late-arriving records with older timestamps are not automatically captured.



Customer and product dimensions retain current attributes rather than maintaining historical versions.



The data quality tests cover selected keys, relationships and status values. Passing these tests does not guarantee that every source attribute is free from errors.



\## 7. Conclusion



The implemented data quality measures improved data consistency, prevented duplicate records and validated key relationships within the warehouse. All 20 configured dbt tests passed, and the analytical models were successfully used to answer the five business questions.





\## Connection Failure and Recovery Testing



A controlled connection failure test was conducted on December 8, 2026, by temporarily changing the destination database port from 5432 to 5433.



The pipeline detected the connection failure, attempted to reconnect three times, logged the error and terminated without proceeding to data loading.



After restoring the correct port, the incremental pipeline was executed again. A temporary connection failure occurred, but the retry mechanism successfully recovered. The pipeline subsequently processed 56 records and completed successfully.



These results demonstrate connection-level fault handling, retry functionality, error logging and successful recovery after correcting the database configuration.





