# Warehouse Entity Relationship Diagram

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

        text first_name

        text last_name

        text customer_name

        text email

        date signup_date

        boolean is_active

    }

    DIM_PRODUCT {

        text product_key PK

        bigint product_id

        text sku

        text product_name

        text category_name

        numeric unit_price

        numeric cost_price

        boolean is_active

    }

    DIM_DATE {

        integer date_key PK

        date date_day

        integer year

        integer quarter

        integer month

        text month_name

        integer day

        text day_name

    }

    FACT_ORDER_ITEMS {

        bigint order_item_id PK

        bigint order_id

        text customer_key FK

        text product_key FK

        integer date_key FK

        text order_status

        integer quantity

        numeric unit_price

        numeric discount_pct

        numeric gross_sales

        numeric discount_amount

        numeric net_sales

        timestamptz updated_at

    }

    FACT_PAYMENTS {

        bigint payment_id PK

        bigint order_id

        text customer_key FK

        integer date_key FK

        text payment_method

        text payment_status

        numeric amount

        timestamptz paid_at

        timestamptz updated_at

        integer is_successful

    }

```

## Grain

Each row in fact_order_items represents one order item,

while each row in fact_payments represents one payment attempt.

## Design Decision

Sales and payments are stored in separate fact tables because

an order may have multiple payment attempts. This prevents

double counting revenue when analysing payment records.

Customer and product dimensions use MD5-generated surrogate

keys, while the date dimension uses an integer date key.

The dimensions retain current attributes rather than historical

versions, following the SCD Type 1 approach.



