-- ============================================================
-- 02_alter_table.sql
-- Purpose: Evolve schema with renamed column, unique rule,
--          and reorder_level threshold
-- ============================================================

-- 1. Rename item_name to product_name
ALTER TABLE public.products
    RENAME COLUMN item_name TO product_name;

-- 2. Prevent duplicate product names
ALTER TABLE public.products
    ADD CONSTRAINT unique_product_name UNIQUE (product_name);

-- 3. Add required reorder_level column (default 5, non-negative)
ALTER TABLE public.products
    ADD COLUMN reorder_level INT NOT NULL DEFAULT 5 CHECK (reorder_level >= 0);

-- Inspection command used in SQL Shell (psql):
-- \d public.products
