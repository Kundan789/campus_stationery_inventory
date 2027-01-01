# Results & Inventory Analysis

Verification outputs captured from running the project in SQL Shell (`psql`) against the `campus_stationery` database.

> **Environment note:** Executed on PostgreSQL Server `19.0` using `psql 17.5` (user `postgres`). A minor client/server version warning was displayed on connect, with no impact on any of the SQL commands or outputs below.

---

## 1. Schema Verification

### After `sql/01_create_table.sql` (`\dt` and `\d products`)

```text
          List of relations
 Schema |   Name   | Type  |  Owner
--------+----------+-------+----------
 public | products | table | postgres
(1 row)

                       Table "public.products"
   Column   |         Type          | Collation | Nullable | Default
------------+-----------------------+-----------+----------+---------
 product_id | integer               |           | not null |
 item_name  | character varying(80) |           | not null |
 category   | character varying(30) |           | not null |
 unit_price | numeric(8,2)          |           | not null |
 stock_qty  | integer               |           | not null | 0
Indexes:
    "products_pkey" PRIMARY KEY, btree (product_id)
Check constraints:
    "products_stock_qty_check" CHECK (stock_qty >= 0)
    "products_unit_price_check" CHECK (unit_price > 0::numeric)
```

### After `sql/02_alter_table.sql` (`\d products`)

Six columns confirmed, with `item_name` renamed to `product_name`, `unique_product_name` constraint added, and `reorder_level` defaulting to `5`:

```text
                        Table "public.products"
    Column     |         Type          | Collation | Nullable | Default
---------------+-----------------------+-----------+----------+---------
 product_id    | integer               |           | not null |
 product_name  | character varying(80) |           | not null |
 category      | character varying(30) |           | not null |
 unit_price    | numeric(8,2)          |           | not null |
 stock_qty     | integer               |           | not null | 0
 reorder_level | integer               |           | not null | 5
Indexes:
    "products_pkey" PRIMARY KEY, btree (product_id)
    "unique_product_name" UNIQUE CONSTRAINT, btree (product_name)
Check constraints:
    "products_reorder_level_check" CHECK (reorder_level >= 0)
    "products_stock_qty_check" CHECK (stock_qty >= 0)
    "products_unit_price_check" CHECK (unit_price > 0::numeric)
```

---

## 2. DCL / Permissions Lab Check (`sql/permissions_lab.sql`)

| Step | Command | Output (`has_table_privilege`) | Result |
| --- | --- | :---: | --- |
| 1 | `BEGIN;` → `CREATE ROLE campus_stationery_reader_demo NOLOGIN;` | — | Temporary role created inside transaction |
| 2 | `GRANT SELECT ON products TO campus_stationery_reader_demo;` | `t` | Read privilege granted |
| 3 | `REVOKE SELECT ON products FROM campus_stationery_reader_demo;` | `f` | Read privilege revoked |
| 4 | `ROLLBACK;` | — | Practice role cleanly removed |

---

## 3. Transaction Checks (`sql/03_stock_records.sql`)

### Opening Records

```text
INSERT 0 8
```

### Sale Transaction (4 A5 Notebooks — `product_id = 101`)

| Check | Expected | Observed |
| --- | :---: | :---: |
| Rows updated | `1` | `1` (`UPDATE 1`) |
| Remaining `stock_qty` for `product_id = 101` | `14` | `14` |

> **Note:** In the original interactive `psql` transcript, `COMMIT;` returned `WARNING: there is no transaction in progress` because `BEGIN;` was omitted before the `UPDATE`, and the `AND stock_qty >= 4` guard was omitted from the `WHERE` clause. Both `BEGIN;` and `AND stock_qty >= 4` have been included in [`sql/03_stock_records.sql`](sql/03_stock_records.sql) so the script matches the assignment specification cleanly.

### Delete & Rollback Recovery (`product_id = 104` — Glue Stick)

| Check | Inside Transaction (after `DELETE`) | After `ROLLBACK` |
| --- | :---: | :---: |
| Total rows (`COUNT(product_id)`) | `7` | `8` |
| Matching rows (`WHERE product_id = 104`) | `0` | `1` |

Glue Stick (`104`) was successfully restored to the catalog with `stock_qty = 0`.

---

## 4. Inventory Report Outputs (`sql/04_reports.sql`)

### Report 1: Product Catalog

*What products does the shop carry after the sale?*

| product_id | product_name | category | unit_price (₹) | stock_qty | reorder_level |
| ---: | --- | --- | ---: | ---: | ---: |
| 101 | A5 Notebook | Paper | 60.00 | 14 | 5 |
| 102 | Blue Pen | Writing | 10.00 | 5 | 5 |
| 103 | Sketch Pen Set | Art | 90.00 | 4 | 5 |
| 104 | Glue Stick | Craft | 25.00 | 0 | 5 |
| 105 | Graph Pad | Paper | 45.00 | 5 | 5 |
| 106 | HB Pencil | Writing | 5.00 | 30 | 5 |
| 107 | Drawing Book | Art | 75.00 | 3 | 5 |
| 108 | Stapler | Desk | 120.00 | 8 | 5 |

*(8 rows — matches expected count)*

### Report 2: Sold-Out Products

*Which products have zero stock?*

| product_id | product_name |
| ---: | --- |
| 104 | Glue Stick |

*(1 row)*

### Report 3: Reorder List

*Which products are at or below their reorder level?*

| product_id | product_name | stock_qty | reorder_level |
| ---: | --- | ---: | ---: |
| 104 | Glue Stick | 0 | 5 |
| 107 | Drawing Book | 3 | 5 |
| 103 | Sketch Pen Set | 4 | 5 |
| 102 | Blue Pen | 5 | 5 |
| 105 | Graph Pad | 5 | 5 |

*(5 rows — products with stock equal to their reorder level of 5 are correctly included)*

### Report 4: Highest Stock Value

*Which three products have the greatest remaining stock value?*

| product_name | stock_value (₹) |
| --- | ---: |
| Stapler | 960.00 |
| A5 Notebook | 840.00 |
| Sketch Pen Set | 360.00 |

*(3 rows)*

### Report 5: Inventory Totals

*How many units remain, and what are they worth at the listed prices?*

| total_qty | total_value (₹) |
| ---: | ---: |
| 69 | 2810.00 |

*(1 row)*

### Report 6: Category Summary

*How is stock value distributed across categories?*

| category | total_product | total_value (₹) |
| --- | ---: | ---: |
| Paper | 2 | 1065.00 |
| Desk | 1 | 960.00 |
| Art | 2 | 585.00 |
| Writing | 2 | 200.00 |
| Craft | 1 | 0.00 |

*(5 rows)*

### Cross-Report Consistency Check

- **Catalog row count:** `8` products ✅
- **Category totals vs. Report 5:** `1065.00 + 960.00 + 585.00 + 200.00 + 0.00 = ₹2,810.00` (exact match with Report 5) ✅
- **Total products across categories:** `2 + 1 + 2 + 2 + 1 = 8` ✅

---

## 5. Purchase Recommendation for the Shopkeeper

**Question:** *If the shop can place only one purchase order this week, which product should be reordered first, and why?*

**Recommendation: Reorder `Glue Stick` (`product_id = 104`, Craft category, ₹25.00/unit) first.**

- **Current stock:** `0` units (completely sold out — the **only** zero-stock product in Report 2 and holding `₹0.00` of value for the entire Craft category in Report 6).
- **Reorder level:** `5` units, leaving a **shortfall of 5 units** — the largest deficit of any item on the reorder list.
- **Next priorities (for future orders):**
  1. `Drawing Book` (`107`) — `3` in stock vs. reorder level `5` (short by 2 units).
  2. `Sketch Pen Set` (`103`) — `4` in stock vs. reorder level `5` (short by 1 unit).
  3. `Blue Pen` (`102`) and `Graph Pad` (`105`) — both sitting right at `5` units (reorder level `5`), so monitor them closely after upcoming sales.
