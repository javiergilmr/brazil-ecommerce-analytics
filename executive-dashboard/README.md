# Executive Dashboard

> **Non-profit professional demonstration.** Portfolio project, not a commercial product and not affiliated with Olist. See the **About Us** page inside the dashboard.

A minimalist executive dashboard in a single `.html` file (web and mobile, light/dark mode, English · Spanish · Portuguese), powered by SQL. It works with real e-commerce data (Olist) or with a fictitious database, on SQLite or PostgreSQL.

## Requirements

- Python 3.9+
- Nothing else. `server.py` and `load_olist.py` only use the standard library.
- Optional: `psycopg`, only for `--backend postgres` (see [requirements.txt](requirements.txt)).

## Quick start

```bash
python server.py --dataset demo
```

Open **http://localhost:8000**. The first time, `data/exec_dash.db` (SQLite) is created with 24 months of fictitious data and the dashboard connects to the database automatically. The sidebar shows *Connected · SQLite*.

- The KPIs scroll in a **continuous ticker** (right to left). It pauses on hover and, if the system asks to reduce motion, it becomes a scrollable row.
- **+ Simulate sale** (in *Recent activity*) inserts a real sale into the database. The KPIs and the activity feed update immediately.
- The dashboard refreshes itself every 60 seconds.
- `python server.py --dataset demo --reset` regenerates the fictitious database from scratch.
- `python server.py` opens Olist by default (see below). Until `data/olist.db` exists, the dashboard shows a sample shaped like Olist, labeled *Demo data*.

### Languages and the About Us page

- The dashboard is available in **English, Spanish and Portuguese** (ES · EN · PT, top right). By default it follows the browser language and remembers your choice; `?lang=pt` forces one. Text, month names, number formats (`1.234,5` in Portuguese) and the names of categories and assumptions all change. Olist product names that have no entry in `NAMES`, and review comments, are shown exactly as they come from the database.
- **About Us** (sidebar, or `#about`): the purpose of the project, the end-to-end process, tools, data transparency and the notice that this is a **non-profit professional demonstration** with no affiliation with Olist. This page is always shown in English; set `ABOUT_LANG` to `'auto'` in `dashboard.html` to make it follow the interface language. Edit the `ABOUT` object in `dashboard.html` to change the name and links, or to add LinkedIn and email (they stay hidden while empty).
- To add or fix a translation, the strings live in the `T` (interface) and `NAMES` (database values) objects of `dashboard.html`.

### `server.py` options

| Option | Environment variable | Default | Description |
|---|---|---|---|
| `--dataset {olist,demo}` | `DATASET` | `olist` | Real Olist data or fictitious database |
| `--backend {sqlite,postgres}` | `DB_BACKEND` | `sqlite` | Database engine |
| `--port N` | `PORT` | `8000` | Server port (listens on `127.0.0.1`) |
| `--reset` | | | Regenerates the fictitious database (SQLite or the PostgreSQL `exec_dash` schema) |

### Virtual environment (optional)

Only needed to install `psycopg` (PostgreSQL).

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1        # Git Bash: source .venv/Scripts/activate
pip install -r requirements.txt
```

## Structure

```
executive-dashboard/
├── dashboard.html              # Dashboard (web + mobile)
├── server.py                   # Server + API (standard library only)
├── load_olist.py               # Loads the public Olist dataset
├── requirements.txt            # Optional dependencies (PostgreSQL)
├── requirements-analysis.txt   # Dependencies of the EDA notebook
├── analysis/                   # EDA: eda_olist.ipynb + figures/
├── docs/img/                   # Screenshots and GIF for the README
├── data/                       # SQLite databases and raw CSVs (not uploaded to Git)
│   └── raw/olist/              #   Kaggle CSV files
└── sql/
    ├── sqlite/                 # Local engine (default)
    │   ├── 00_schema.sql       #   data model (shared by both sources)
    │   ├── 01_seed_demo.sql    #   fictitious data
    │   ├── 01_schema_seed.sql
    │   └── 02_queries.sql      #   dashboard queries
    └── postgres/               # Same model for PostgreSQL
        ├── 01_schema_seed.sql  #   exec_dash schema + fictitious data
        └── 02_queries.sql
```

## Real data: Olist (Brazilian e-commerce)

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): about 100k real orders from 2016–2018. CC BY-NC-SA 4.0 license: non-commercial use, with attribution.

1. Download the dataset from Kaggle and unzip the CSV files into `data/raw/olist/`.
2. `python load_olist.py` creates `data/olist.db` with the same data model.
3. `python server.py` and open http://localhost:8000.

What is used from the dataset:

- **Revenue** = price + freight of each order line (real). Canceled or unavailable orders are excluded.
- **Period**: Jan 2017 to Aug 2018. The months at both ends have very few orders.
- **Categories**: Olist's ~70 categories are grouped into 5 macro-categories. Each original category is a "product".
- **Activity**: latest orders and latest 1–2 star reviews (real).
- **Expenses**: Olist does not publish costs, so they are **modeled** with the documented assumptions in `SUPUESTOS` (`load_olist.py`): cost of goods 60%, real freight, marketing 7%, payment fees 2.5% and a fixed R$25,000 per month.

In the dashboard, with Olist:

- Extra KPIs with real data: **unique customers** and **ticket per customer** (dataset `resumen_mensual`).
- Expenses, profit and margin carry the *Modeled* label, and the donut chart shows the assumption behind each expense (dataset `supuestos_gastos`).
- The Top 5 shows the original Olist categories with their macro-category.
- The **category slicer** (next to the month) works like Power BI: checkboxes per macro-category and per product (e.g. *Home & furniture › Furniture & decor*), multi-select, expandable groups and a text search that ignores accents. With nothing checked there is no filtering. It applies to the 6 financial KPIs and the chart, highlights the chosen categories and filters the Top 5.
  - With more than one category or product, *Unique customers* and *Ticket* are marked as approximate: a customer who bought in several is counted more than once.
  - `load_olist.py` attributes expenses to each product: the variable part with its real price and freight, and the fixed cost according to its share of revenue (datasets `resumen_categoria`, `gastos_por_categoria_ingreso`, `resumen_producto` and `gastos_por_producto`). With the fictitious database, expenses are prorated by revenue.
- **Customer experience (real data):** three extra KPIs (*On-time deliveries*, *Average rating*, *Delivery days*), a chart of % late deliveries vs. rating, a table of delivery performance by state and an **Insights** section computed from the data. They are fed by `entregas_mensual`, `entregas_estado` and `recompra`. They are computed per order, so they **do not use the category filter** (the dashboard says so). To get them, re-run `python load_olist.py`, which now also loads the `fact_pedidos` table.
- It is a read-only dataset, so the *Simulate sale* button is hidden.

## Exploratory analysis (EDA)

[analysis/eda_olist.ipynb](analysis/eda_olist.ipynb) documents the analytical process on the real Olist data: quality audit, cleaning rules (with rows affected), sales, categories, geography, deliveries vs. reviews, repurchase and payments, closing with insights and recommendations. The charts are saved in [analysis/figures/](analysis/figures/). The notebook narrative is written in Spanish.

Headlines: the 8% of orders delivered late drop the rating from 4.29 to 2.57 and generate 34% of the negative reviews; only 3% of customers buy again; growth flattens out from April 2018.

```bash
pip install -r requirements-analysis.txt
jupyter lab analysis/eda_olist.ipynb      # requires the CSV files in data/raw/olist/
```

## How the data flows

```
SQLite / PostgreSQL  →  sql/<engine>/02_queries.sql  →  server.py (/api/dashboard)  →  dashboard.html
```

Each `-- name: <key>` block in `02_queries.sql` is a dataset in the JSON. Dataset and column names are in Spanish, as in the SQL files:

| Dataset | Columns |
|---|---|
| `ingresos_categoria` | mes, categoria, ingresos |
| `gastos_categoria` | mes, categoria, gastos |
| `ingresos_producto` | mes, producto, categoria, ingresos |
| `actividad` | ts, tipo, titulo, detalle |
| `entregas_mensual` *(optional, Olist)* | mes, entregados, tardias, dias_total, resenas, estrellas, negativas, resenas_tarde, estrellas_tarde, negativas_tarde |
| `entregas_estado` *(optional, Olist)* | estado, pedidos, ingresos, entregados, tardias, dias_prom |
| `recompra` *(optional, Olist)* | clientes, recompradores |

The browser calculates the KPIs (revenue, expenses, profit, margin and their changes). `kpis_mensuales` (and `GET /api/kpis`) computes the same in SQL as a cross-check.

## API

| Method | Route | Description |
|---|---|---|
| GET | `/api/dashboard` | All datasets + `meta` (engine) |
| GET | `/api/kpis` | Monthly KPIs computed in SQL |
| POST | `/api/simular-venta` | Inserts a random sale (fictitious database only) |

## Using PostgreSQL

PostgreSQL is free. You can install it on your PC ([postgresql.org/download](https://www.postgresql.org/download/)) or use the free tier of a cloud service such as [Neon](https://neon.tech) or [Supabase](https://supabase.com).

1. `pip install -r requirements.txt` (installs `psycopg`).
2. Tell it how to connect, with **one** of these two options:
   - `DATABASE_URL`: the full connection string. This is what Neon and Supabase give you.
   - The standard PostgreSQL variables: `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER` and `PGPASSWORD`.
3. `python server.py --backend postgres`

```powershell
$env:DATABASE_URL = "postgresql://user:password@localhost:5432/postgres"
python server.py --backend postgres
```

The first time, `server.py` creates the `exec_dash` schema and fills it with 24 months of fictitious data ([sql/postgres/01_schema_seed.sql](sql/postgres/01_schema_seed.sql)). The sidebar shows *Connected · PostgreSQL · fictitious data* and *+ Simulate sale* inserts sales into the database.

- `--reset` drops and recreates the `exec_dash` schema (only that schema; the rest of the database is untouched).
- With PostgreSQL the fictitious data is always used. `--dataset` only applies to SQLite.
- Do not store the password in code or in Git. `.env` is already in `.gitignore`.

## Demo mode

If you open `dashboard.html` by double-clicking it (no server), it uses sample data generated in the browser with the same shape as Olist and shows *Demo data*. In this mode the delivery metrics and the Insights do not appear, because they depend on the real orders. `?demo` forces this mode and `?api=<url>` points to another API.
