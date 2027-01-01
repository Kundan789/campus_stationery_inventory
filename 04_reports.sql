-- ============================================================
-- 04_reports.sql
-- Purpose: Six inventory reporting queries after the sale
-- ============================================================

-- Report 1: Product catalog
-- What products does the shop carry after the sale?
SELECT *
FROM public.products
ORDER BY product_id;

-- Report 2: Sold-out products
-- Which products have zero stock?
SELECT product_id, product_name
FROM public.products
WHERE stock_qty = 0
ORDER BY product_id;

-- Report 3: Reorder list
-- Which products are at or below their reorder level?
SELECT product_id, product_name, stock_qty, reorder_level
FROM public.products
WHERE stock_qty <= reorder_level
ORDER BY stock_qty, product_id;

-- Report 4: Highest stock value
-- Which three products have the greatest remaining stock value?
SELECT product_name, (unit_price * stock_qty) AS stock_value
FROM public.products
ORDER BY unit_price * stock_qty DESC, product_id
LIMIT 3;

-- Report 5: Inventory totals
-- How many units remain, and what are they worth at the listed prices?
SELECT SUM(stock_qty) AS total_qty, SUM(total_value) AS total_value
FROM (
    SELECT stock_qty * unit_price AS total_value, stock_qty
    FROM public.products
) t;

-- Report 6: Category summary
-- How is stock value distributed across categories?
SELECT category, COUNT(product_id) AS total_product, SUM(total_value) AS total_value
FROM (
    SELECT category, product_id, stock_qty * unit_price AS total_value
    FROM public.products
) t
GROUP BY category
ORDER BY total_value DESC, category;
