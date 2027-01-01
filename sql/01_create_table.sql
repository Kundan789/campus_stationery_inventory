-- ============================================================
-- 01_create_table.sql
-- Purpose: Create the initial public.products inventory table
-- ============================================================
-- Run these two setup commands once in psql before executing this file:
--   CREATE DATABASE campus_stationery;
--   \c campus_stationery

CREATE TABLE public.products (
    product_id INT PRIMARY KEY,
    item_name  VARCHAR(80) NOT NULL,
    category   VARCHAR(30) NOT NULL,
    unit_price NUMERIC(8,2) NOT NULL CHECK (unit_price > 0),
    stock_qty  INT NOT NULL DEFAULT 0 CHECK (stock_qty >= 0)
);

-- Inspection commands used in SQL Shell (psql):
-- \dt
-- \d public.products
