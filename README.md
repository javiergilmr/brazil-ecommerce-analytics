# Sales Dashboard

Repositorio de dashboards de ventas. Por ahora contiene un proyecto:

| Proyecto | Descripción |
|---|---|
| [executive-dashboard](executive-dashboard/) | Dashboard ejecutivo en un solo `.html` (web + móvil, modo claro/oscuro) con KPIs de ingresos, gastos, utilidad y margen. Lo alimenta SQL desde SQLite o PostgreSQL, con datos reales de e-commerce (Olist) o una base ficticia. |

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

Los pasos completos están en el [README del proyecto](executive-dashboard/README.md).

## Estructura

```
sales-dashboard/
├── README.md
└── executive-dashboard/        # Dashboard ejecutivo
    ├── dashboard.html          #   front-end (un solo archivo)
    ├── sobre-mi.html           #   página "Sobre mí"
    ├── server.py               #   servidor + API
    ├── load_olist.py           #   carga del dataset Olist
    ├── requirements.txt        #   dependencias opcionales (PostgreSQL)
    ├── data/                   #   bases SQLite y CSV (fuera de Git)
    └── sql/                    #   esquema y consultas (SQLite / PostgreSQL)
```

## Tecnologías

- **Back-end:** Python (solo librería estándar: `http.server`, `sqlite3`)
- **Base de datos:** SQLite (local) o PostgreSQL
- **Front-end:** HTML, CSS y JavaScript en un solo archivo

## Datos

Los datos reales vienen del [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (licencia CC BY-NC-SA 4.0: uso no comercial y con atribución). Las bases de datos y los CSV no se suben al repositorio.
