# Sales Dashboard

> **ES · Demostración profesional sin fines de lucro.** Proyecto de portafolio: no es un producto comercial ni está afiliado a Olist. Datos públicos de Olist bajo CC BY-NC-SA 4.0 (uso no comercial, con atribución).
> **EN · Non-profit professional demonstration.** Portfolio project: not a commercial product and not affiliated with Olist. Public Olist data under CC BY-NC-SA 4.0 (non-commercial use, with attribution).
> **PT · Demonstração profissional sem fins lucrativos.** Projeto de portfólio: não é um produto comercial nem é afiliado ao Olist. Dados públicos do Olist sob CC BY-NC-SA 4.0 (uso não comercial, com atribuição).

Repositorio de portafolio de analítica de datos. Muestra el ciclo completo con datos reales de e-commerce: **limpieza → análisis → BI → insights**. Por ahora contiene un proyecto:

| Proyecto | Descripción |
|---|---|
| [executive-dashboard](executive-dashboard/) | Dashboard ejecutivo en un solo `.html` (web + móvil, modo claro/oscuro, **español · inglés · portugués**) alimentado por SQL (SQLite o PostgreSQL), más un notebook de análisis exploratorio. Datos reales de e-commerce (Olist) o una base ficticia. |

## Vista previa

![Recorrido del dashboard: KPIs en movimiento, filtro de categorías, entregas e insights, tres idiomas, modo oscuro y la página Acerca de](executive-dashboard/docs/img/demo.gif)

| | |
|---|---|
| ![Dashboard principal](executive-dashboard/docs/img/01-dashboard.png) | ![Filtro de categorías tipo Power BI](executive-dashboard/docs/img/03-filtro-categorias.png) |
| **Dashboard principal:** KPIs en cinta, ingresos vs. gastos y desglose por categoría. | **Filtro de categorías** tipo Power BI: todo el dashboard se recalcula. |
| ![Entregas, cumplimiento por estado e insights](executive-dashboard/docs/img/02-entregas-insights.png) | ![Modo oscuro](executive-dashboard/docs/img/04-modo-oscuro.png) |
| **Entregas e insights** calculados con datos reales. | **Modo oscuro**, además de claro. |
| ![Página About Us en inglés](executive-dashboard/docs/img/05-about.png) | ![Vista móvil en portugués](executive-dashboard/docs/img/06-movil.png) |
| **About Us**: propósito, proceso y transparencia de los datos (aquí en inglés). | **Móvil**, aquí en portugués. |

## Qué demuestra

| Etapa | Dónde verlo |
|---|---|
| **Limpieza de datos** | [Notebook de EDA](executive-dashboard/analysis/eda_olist.ipynb): 12 verificaciones de calidad y 6 reglas de limpieza justificadas, con las filas afectadas por cada una. |
| **Análisis** | El mismo notebook: tendencias y estacionalidad, categorías, geografía, entregas frente a reseñas, recompra y pagos. |
| **BI** | El dashboard: 9 KPIs en una cinta animada, filtro de categorías tipo Power BI, gráficos de ingresos y de entregas, cumplimiento por estado, modelo en SQL en dos motores y una API en Python. |
| **Insights** | Seis hallazgos con evidencia y acción recomendada en el notebook; cuatro se calculan en vivo en el dashboard. |

Hallazgos principales (datos reales de Olist, 2017–2018):

- El **8.1%** de los pedidos llega tarde. Su calificación media es **2.57 ★** frente a **4.29 ★** a tiempo, y generan el **34%** de las reseñas negativas.
- Solo el **3%** de los clientes vuelve a comprar, sin importar cómo calificaron su primera compra.
- São Paulo concentra el **37%** de los ingresos, y el crecimiento se estanca desde abril de 2018.
- Los gastos son **modelados** (Olist no publica costos), por eso no se sacan conclusiones de rentabilidad.

La pestaña **Acerca de / About Us / Sobre nós** del dashboard explica el propósito del proyecto y la transparencia de los datos.

## Inicio rápido

Requiere Python 3.9+. No hay que instalar dependencias.

```bash
git clone https://github.com/javiergilmr/sales-dashboard.git
cd sales-dashboard/executive-dashboard
python server.py --dataset demo
```

Abre **http://localhost:8000**.

- `python server.py --dataset demo` usa una base ficticia que se genera sola.
- `python server.py` usa datos reales de Olist. Antes hay que descargar el dataset y cargarlo con `python load_olist.py`.
- El idioma se cambia arriba a la derecha (ES · EN · PT) o con `?lang=en`.
- El notebook de análisis necesita `pip install -r executive-dashboard/requirements-analysis.txt` y los CSV de Olist en `executive-dashboard/data/raw/olist/`.

Los pasos completos están en el [README del proyecto](executive-dashboard/README.md).

## Estructura

```
sales-dashboard/
├── README.md
└── executive-dashboard/        # Dashboard ejecutivo
    ├── dashboard.html          #   front-end (un solo archivo)
    ├── server.py               #   servidor + API
    ├── load_olist.py           #   carga del dataset Olist (incluye pedidos, entregas y reseñas)
    ├── analysis/               #   EDA: eda_olist.ipynb y gráficas
    ├── requirements.txt        #   dependencias opcionales (PostgreSQL)
    ├── requirements-analysis.txt #  dependencias del notebook
    ├── data/                   #   bases SQLite y CSV (fuera de Git)
    └── sql/                    #   esquema y consultas (SQLite / PostgreSQL)
```

## Tecnologías

- **Back-end:** Python (solo librería estándar: `http.server`, `sqlite3`)
- **Base de datos:** SQLite (local) o PostgreSQL, con consultas SQL (CTEs y funciones de ventana)
- **Análisis:** pandas, Matplotlib y Jupyter
- **Front-end:** HTML, CSS y JavaScript en un solo archivo, con Chart.js
- **Flujo de trabajo:** Git con GitHub Actions (rama → `dev` → `main`)

## Datos

Los datos reales vienen del [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (licencia CC BY-NC-SA 4.0: uso no comercial y con atribución). Las bases de datos y los CSV no se suben al repositorio. Este proyecto es independiente y no está afiliado a Olist.
