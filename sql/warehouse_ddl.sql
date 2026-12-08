--
-- PostgreSQL database dump
--

\restrict g7NgI7DRr9zF5mfvgRhbaNatDvg8CvpzfczqeatMHdQBQI8bbCvc7F1AUtVxS6l

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: analytics; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA analytics;


--
-- Name: audit; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA audit;


--
-- Name: raw; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA raw;


--
-- Name: staging; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA staging;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: watermarks; Type: TABLE; Schema: audit; Owner: -
--

CREATE TABLE audit.watermarks (
    table_name character varying(100) NOT NULL,
    last_updated timestamp with time zone NOT NULL
);


--
-- Name: addresses; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.addresses (
    address_id bigint NOT NULL,
    customer_id bigint,
    address_type text,
    address_line text,
    city text,
    state text,
    country text,
    postal_code text,
    is_default boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: categories; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.categories (
    category_id bigint NOT NULL,
    category_name text,
    description text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: customers; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.customers (
    customer_id bigint NOT NULL,
    first_name text,
    last_name text,
    email text,
    phone text,
    signup_date date,
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: order_items; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.order_items (
    order_item_id bigint NOT NULL,
    order_id bigint,
    product_id bigint,
    quantity bigint,
    unit_price text,
    discount_pct text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: orders; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.orders (
    order_id bigint NOT NULL,
    customer_id bigint,
    shipping_address_id bigint,
    order_date timestamp with time zone,
    status text,
    total_amount text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: payments; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.payments (
    payment_id bigint NOT NULL,
    order_id bigint,
    payment_method text,
    payment_status text,
    amount text,
    transaction_ref text,
    paid_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: products; Type: TABLE; Schema: staging; Owner: -
--

CREATE TABLE staging.products (
    product_id bigint NOT NULL,
    category_id bigint,
    sku text,
    product_name text,
    unit_price text,
    cost_price text,
    is_active boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: watermarks watermarks_pkey; Type: CONSTRAINT; Schema: audit; Owner: -
--

ALTER TABLE ONLY audit.watermarks
    ADD CONSTRAINT watermarks_pkey PRIMARY KEY (table_name);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (address_id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (order_item_id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (order_id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (payment_id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: staging; Owner: -
--

ALTER TABLE ONLY staging.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (product_id);


--
-- PostgreSQL database dump complete
--

\unrestrict g7NgI7DRr9zF5mfvgRhbaNatDvg8CvpzfczqeatMHdQBQI8bbCvc7F1AUtVxS6l

