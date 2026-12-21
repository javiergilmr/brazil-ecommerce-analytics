# Brazil E-commerce Analytics

> **Non-profit professional demonstration.** This is a portfolio project: it is not a commercial product and it is not affiliated with, sponsored by or endorsed by Olist. It uses the public Olist dataset under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) (non-commercial use, with attribution).

A data analytics portfolio repository. It walks through the full cycle on real e-commerce data: **cleaning → analysis → BI → insights**. For now it contains one project:

| Project | Description |
|---|---|
| [executive-dashboard](executive-dashboard/) | A single-file `.html` executive dashboard (web and mobile, light/dark mode, **English · Spanish · Portuguese**) powered by SQL (SQLite or PostgreSQL), plus an exploratory-analysis notebook. Runs on real e-commerce data (Olist) or on a fictitious database. |

## Preview

![Dashboard walkthrough: moving KPI ticker, category filter, deliveries and insights, three languages, dark mode and the About Us page](executive-dashboard/docs/img/demo.gif)

| | |
|---|---|
| ![Main dashboard](executive-dashboard/docs/img/01-dashboard.png) | ![Power BI-style category filter](executive-dashboard/docs/img/03-filtro-categorias.png) |
| **Main dashboard:** KPI ticker, revenue vs. expenses and category breakdown. | **Category filter**, Power BI style: the whole dashboard recalculates. |
| ![Deliveries, state performance and insights](executive-dashboard/docs/img/02-entregas-insights.png) | ![Dark mode](executive-dashboard/docs/img/04-modo-oscuro.png) |
| **Deliveries and insights**, computed from real data. | **Dark mode**, besides light. |
| ![About Us page](executive-dashboard/docs/img/05-about.png) | ![Mobile view](executive-dashboard/docs/img/06-movil.png) |
| **About Us:** purpose, process and data transparency. | **Mobile** layout. |

## What it demonstrates

| Stage | Where to see it |
|---|---|
| **Data cleaning** | [EDA notebook](executive-dashboard/analysis/eda_olist.ipynb): 12 data-quality checks and 6 justified cleaning rules, with the rows affected by each. |
| **Analysis** | The same notebook: trends and seasonality, categories, geography, deliveries vs. reviews, repurchase and payments. |
| **BI** | The dashboard: 9 KPIs in an animated ticker, a Power BI-style category filter, revenue and delivery charts, performance by state, a SQL model on two engines and a Python API. |
| **Insights** | Six findings with evidence and a recommended action in the notebook; four of them are computed live in the dashboard. |

Key findings (real Olist data, 2017–2018):

- **8.1%** of orders arrive late. Their average rating is **2.57 ★** versus **4.29 ★** for on-time orders, and they generate **34%** of the negative reviews.
- Only **3%** of customers buy again, regardless of how they rated their first purchase.
- São Paulo accounts for **37%** of revenue, and growth flattens out from April 2018.
- Expenses are **modeled** (Olist does not publish costs), so no profitability conclusions are drawn.

The **About Us** page of the dashboard explains the purpose of the project and the transparency of the data.

## Quick start

Requires Python 3.9+. No dependencies to install.

```bash
git clone https://github.com/javiergilmr/brazil-ecommerce-analytics.git
cd brazil-ecommerce-analytics/executive-dashboard
python server.py --dataset demo
```

Open **http://localhost:8000**.

- `python server.py --dataset demo` uses a fictitious database that generates itself.
- `python server.py` uses the real Olist data. First download the dataset and load it with `python load_olist.py`.
- Switch the language at the top right (ES · EN · PT) or with `?lang=en`.
- The analysis notebook needs `pip install -r executive-dashboard/requirements-analysis.txt` and the Olist CSV files in `executive-dashboard/data/raw/olist/`.

The full steps are in the [project README](executive-dashboard/README.md).

## Structure

```
brazil-ecommerce-analytics/
├── README.md
└── executive-dashboard/        # Executive dashboard
    ├── dashboard.html          #   front end (single file)
    ├── server.py               #   server + API
    ├── load_olist.py           #   loads the Olist dataset (orders, deliveries and reviews included)
    ├── analysis/               #   EDA: eda_olist.ipynb and figures
    ├── docs/img/               #   screenshots and GIF used in this README
    ├── requirements.txt        #   optional dependencies (PostgreSQL)
    ├── requirements-analysis.txt #  notebook dependencies
    ├── data/                   #   SQLite databases and CSV files (not in Git)
    └── sql/                    #   schema and queries (SQLite / PostgreSQL)
```

## Technologies

- **Back end:** Python (standard library only: `http.server`, `sqlite3`)
- **Database:** SQLite (local) or PostgreSQL, with SQL queries (CTEs and window functions)
- **Analysis:** pandas, Matplotlib and Jupyter
- **Front end:** HTML, CSS and JavaScript in a single file, with Chart.js
- **Workflow:** Git with GitHub Actions (branch → `dev` → `main`)

## Data

The real data comes from the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (CC BY-NC-SA 4.0 license: non-commercial use, with attribution). The databases and CSV files are not uploaded to the repository. This project is independent and is not affiliated with Olist.
