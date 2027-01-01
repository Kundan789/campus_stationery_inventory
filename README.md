# 📦 Campus Stationery Inventory

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-19.0-336791?style=for-the-badge&logo=postgresql&logoColor=white)
![psql](https://img.shields.io/badge/SQL%20Shell-psql%2017.5-4169E1?style=for-the-badge&logo=gnubash&logoColor=white)
![SQL](https://img.shields.io/badge/Focus-DDL%20%7C%20DML%20%7C%20DCL%20%7C%20TCL-2E7D32?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=for-the-badge)

A beginner-friendly **PostgreSQL** project that models, secures, updates, and analyzes the stock of a campus stationery shop.  
Using real SQL workflows—table design, schema migrations, role permissions, safe transactions, and analytical queries—it answers one practical business question:

> **The shop can place only one purchase order this week. Which product should it reorder first, and why?**

---

## 🎯 Key Finding at a Glance

| Metric | Value |
| :--- | :---: |
| Total products tracked | **8** |
| Remaining units (after sale of 4 A5 Notebooks) | **69** |
| Total remaining inventory value | **₹2,810.00** |
| Products at or below reorder level (`≤ 5`) | **5** |
| **Top reorder priority** | **Glue Stick (`ID 104`) — 0 / 5 units in stock** |

See [`results.md`](results.md) for full query outputs, transaction checks, and the detailed purchase recommendation.

---

## 🗂️ Repository Structure

```text
.
├── README.md                  # Project brief, dataset, schema & setup guide
├── results.md                 # Verified psql outputs, checks & recommendation
└── sql/
    ├── 01_create_table.sql    # Initial public.products table definition (DDL)
    ├── 02_alter_table.sql     # Column rename, UNIQUE rule & reorder_level (DDL)
    ├── permissions_lab.sql    # NOLOGIN role, GRANT, REVOKE & ROLLBACK check (DCL)
    ├── 03_stock_records.sql   # Seed data, sale COMMIT & delete ROLLBACK (DML/TCL)
    └── 04_reports.sql         # Six labeled inventory reporting queries (DQL)
```

---

## 🔄 Project Workflow

```mermaid
flowchart LR
    A["1. Setup DB<br/>campus_stationery"] --> B["2. Create Table<br/>01_create_table.sql"]
    B --> C["3. Alter Schema<br/>02_alter_table.sql"]
    C --> D["4. Permissions Lab<br/>permissions_lab.sql"]
    C --> E["5. Seed & Transactions<br/>03_stock_records.sql"]
    E --> F["6. Six Reports<br/>04_reports.sql"]
    F --> G["7. Decision<br/>results.md"]
```

---

## 📋 Dataset (Opening Inventory)

Eight stationery items inserted into `public.products` via a single multi-row `INSERT`.  
`reorder_level` is omitted during insert so PostgreSQL applies the column's `DEFAULT 5`.

| Product ID | Product Name | Category | Unit Price (₹) | Opening Stock | Reorder Level (default) |
| ---: | --- | --- | ---: | ---: | ---: |
| 101 | A5 Notebook | Paper | 60.00 | 18 | 5 |
| 102 | Blue Pen | Writing | 10.00 | 5 | 5 |
| 103 | Sketch Pen Set | Art | 90.00 | 4 | 5 |
| 104 | Glue Stick | Craft | 25.00 | 0 | 5 |
| 105 | Graph Pad | Paper | 45.00 | 5 | 5 |
| 106 | HB Pencil | Writing | 5.00 | 30 | 5 |
| 107 | Drawing Book | Art | 75.00 | 3 | 5 |
| 108 | Stapler | Desk | 120.00 | 8 | 5 |

---

## 🧱 Final Table Schema (`public.products`)

Built in two stages (`01_create_table.sql` → `02_alter_table.sql`):

| Column | Data Type | Nullable | Default | Constraints |
| --- | --- | :---: | :---: | --- |
| `product_id` | `INTEGER` | `NO` | — | `PRIMARY KEY` |
| `product_name` | `VARCHAR(80)` | `NO` | — | `UNIQUE` (`unique_product_name`, renamed from `item_name`) |
| `category` | `VARCHAR(30)` | `NO` | — | `NOT NULL` |
| `unit_price` | `NUMERIC(8,2)` | `NO` | — | `CHECK (unit_price > 0)` |
| `stock_qty` | `INTEGER` | `NO` | `0` | `CHECK (stock_qty >= 0)` |
| `reorder_level` | `INTEGER` | `NO` | `5` | `CHECK (reorder_level >= 0)` |

---

## 🧪 Core Concepts & Exercises Covered

- **DDL (`CREATE`, `ALTER`):** Defined strong data integrity with `PRIMARY KEY`, `NOT NULL`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints, then evolved the table without losing structure.
- **DCL (`CREATE ROLE`, `GRANT`, `REVOKE`):** Created a temporary `NOLOGIN` role (`campus_stationery_reader_demo`), confirmed `SELECT` access via `has_table_privilege(...)` (`t` → `f`), and rolled back the transaction to leave the server clean.
- **DML & TCL (`INSERT`, `UPDATE`, `DELETE`, `BEGIN`, `COMMIT`, `ROLLBACK`):**
  - Recorded a sale of **4 A5 Notebooks** (`18 → 14` remaining, guarded with `AND stock_qty >= 4`).
  - Simulated an accidental deletion of **Glue Stick (`104`)**, verified counts changed (`8 → 7` total, `1 → 0` matching), and recovered it with `ROLLBACK` (`7 → 8`, `0 → 1`).
- **Reporting (DQL):** Answered six business questions covering full catalog, sold-out items, reorder alerts, top-3 stock value, inventory totals, and category value distribution.

---

## ⚙️ Requirements

- **PostgreSQL** (tested on server `19.0`)
- **SQL Shell (`psql`)** (tested on client `17.5`)
- A role with permissions to create databases and roles (e.g., `postgres`) for the setup and permissions lab steps

---

## 🚀 How to Run

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd campus-stationery-inventory
   ```

2. **Create and connect to the database in `psql`**
   ```sql
   CREATE DATABASE campus_stationery;
   \c campus_stationery
   ```

3. **Run the SQL scripts in order**
   ```sql
   \i sql/01_create_table.sql
   \i sql/02_alter_table.sql
   \i sql/permissions_lab.sql
   \i sql/03_stock_records.sql
   \i sql/04_reports.sql
   ```

   Or from your terminal using `psql`:
   ```bash
   psql -U postgres -d campus_stationery -f sql/01_create_table.sql
   psql -U postgres -d campus_stationery -f sql/02_alter_table.sql
   psql -U postgres -d campus_stationery -f sql/permissions_lab.sql
   psql -U postgres -d campus_stationery -f sql/03_stock_records.sql
   psql -U postgres -d campus_stationery -f sql/04_reports.sql
   ```

4. **Verify your output**
   Compare your results against [`results.md`](results.md):
   - Catalog returns **8 rows**
   - `Glue Stick` (`104`) is the only product with `stock_qty = 0`
   - Reorder list returns **5 rows** (including items at exactly `5` units)
   - Sum of Report 6 category values equals Report 5 total (`₹2,810.00`)

---

## 📊 Reports Included (`sql/04_reports.sql`)

| # | Report | Business Question |
| :-: | --- | --- |
| 1 | Product catalog | What products does the shop carry after the sale? |
| 2 | Sold-out products | Which products have zero stock? |
| 3 | Reorder list | Which products are at or below their reorder level? |
| 4 | Highest stock value | Which three products have the greatest remaining stock value? |
| 5 | Inventory totals | How many units remain, and what are they worth at listed prices? |
| 6 | Category summary | How is stock value distributed across categories? |

---

## 📌 Reference

Based on the **Campus Stationery Inventory** PostgreSQL project specification (`Campus_Stationery_Inventory.pdf`).
