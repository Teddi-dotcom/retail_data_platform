\# Warehouse Entity Relationship Diagram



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

&#x20;       text first\_name

&#x20;       text last\_name

&#x20;       text customer\_name

&#x20;       text email

&#x20;       date signup\_date

&#x20;       boolean is\_active

&#x20;   }



&#x20;   DIM\_PRODUCT {

&#x20;       text product\_key PK

&#x20;       bigint product\_id

&#x20;       text sku

&#x20;       text product\_name

&#x20;       text category\_name

&#x20;       numeric unit\_price

&#x20;       numeric cost\_price

&#x20;       boolean is\_active

&#x20;   }



&#x20;   DIM\_DATE {

&#x20;       integer date\_key PK

&#x20;       date date\_day

&#x20;       integer year

&#x20;       integer quarter

&#x20;       integer month

&#x20;       text month\_name

&#x20;       integer day

&#x20;       text day\_name

&#x20;   }



&#x20;   FACT\_ORDER\_ITEMS {

&#x20;       bigint order\_item\_id PK

&#x20;       bigint order\_id

&#x20;       text customer\_key FK

&#x20;       text product\_key FK

&#x20;       integer date\_key FK

&#x20;       text order\_status

&#x20;       integer quantity

&#x20;       numeric unit\_price

&#x20;       numeric discount\_pct

&#x20;       numeric gross\_sales

&#x20;       numeric discount\_amount

&#x20;       numeric net\_sales

&#x20;       timestamptz updated\_at

&#x20;   }



&#x20;   FACT\_PAYMENTS {

&#x20;       bigint payment\_id PK

&#x20;       bigint order\_id

&#x20;       text customer\_key FK

&#x20;       integer date\_key FK

&#x20;       text payment\_method

&#x20;       text payment\_status

&#x20;       numeric amount

&#x20;       timestamptz paid\_at

&#x20;       timestamptz updated\_at

&#x20;       integer is\_successful

&#x20;   }

```



\## Grain



Each row in fact\_order\_items represents one order item,

while each row in fact\_payments represents one payment attempt.



\## Design Decision



Sales and payments are stored in separate fact tables because

an order may have multiple payment attempts. This prevents

double counting revenue when analysing payment records.



Customer and product dimensions use MD5-generated surrogate

keys, while the date dimension uses an integer date key.



The dimensions retain current attributes rather than historical

versions, following the SCD Type 1 approach.



