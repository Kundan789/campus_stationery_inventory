-- ============================================================
-- 03_stock_records.sql
-- Purpose: Seed opening inventory, record a sale transaction,
--          and verify recovery of a deleted row via ROLLBACK
-- ============================================================

-- 1. Insert eight opening records (reorder_level omitted to use DEFAULT 5)
INSERT INTO public.products (product_id, product_name, category, unit_price, stock_qty)
VALUES
    (101, 'A5 Notebook',    'Paper',   60.00, 18),
    (102, 'Blue Pen',       'Writing', 10.00,  5),
    (103, 'Sketch Pen Set', 'Art',     90.00,  4),
    (104, 'Glue Stick',     'Craft',   25.00,  0),
    (105, 'Graph Pad',      'Paper',   45.00,  5),
    (106, 'HB Pencil',      'Writing',  5.00, 30),
    (107, 'Drawing Book',   'Art',     75.00,  3),
    (108, 'Stapler',        'Desk',   120.00,  8);

-- 2. Record a sale: subtract 4 A5 Notebooks if at least 4 are available
BEGIN;

UPDATE public.products
SET stock_qty = stock_qty - 4
WHERE product_id = 101
  AND stock_qty >= 4;

-- Expected remaining stock: 14
SELECT stock_qty
FROM public.products
WHERE product_id = 101;

COMMIT;

-- 3. Recover a deleted record: delete Glue Stick (104), verify, and roll back
BEGIN;

DELETE FROM public.products
WHERE product_id = 104;

-- Expected total row count inside transaction: 7
SELECT COUNT(product_id) AS total_rows_during_delete
FROM public.products;

-- Expected matching row count inside transaction: 0
SELECT COUNT(product_id) AS product_104_during_delete
FROM public.products
WHERE product_id = 104;

ROLLBACK;

-- Expected total row count after rollback: 8
SELECT COUNT(product_id) AS total_rows_after_rollback
FROM public.products;

-- Expected matching row count after rollback: 1
SELECT COUNT(product_id) AS product_104_after_rollback
FROM public.products
WHERE product_id = 104;
