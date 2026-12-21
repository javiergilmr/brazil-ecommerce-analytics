# Executive Dashboard

Dashboard ejecutivo minimalista en un solo `.html` (web + móvil, modo claro/oscuro, español · inglés · portugués), alimentado por SQL. Funciona con datos reales de e-commerce (Olist) o con una base ficticia, sobre SQLite o PostgreSQL.

## Requisitos

- Python 3.9+
- Nada más. `server.py` y `load_olist.py` solo usan la librería estándar.
- Opcional: `psycopg`, solo para `--backend postgres` (ver [requirements.txt](requirements.txt)).

## Inicio rápido

```bash
python server.py --dataset demo
```

Abre **http://localhost:8000**. La primera vez se crea `data/exec_dash.db` (SQLite) con 24 meses de datos ficticios y el dashboard se conecta a la base de forma automática. En la barra lateral aparece *Conectado · SQLite*.

- Los KPIs se desplazan en una **cinta continua** (de derecha a izquierda); se detiene al pasar el cursor y, si el sistema pide reducir el movimiento, queda como fila con scroll.
- **+ Simular venta** (en *Actividad reciente*) inserta una venta real en la base. Los KPIs y la actividad se actualizan al instante.
- El dashboard se refresca solo cada 60 segundos.
- `python server.py --dataset demo --reset` regenera la base ficticia desde cero.
- `python server.py` abre Olist por defecto (ver abajo). Mientras no exista `data/olist.db`, el dashboard muestra una muestra con forma de Olist marcada como *Datos demo*.

### Idiomas y página «Acerca de»

- El dashboard está en **español, inglés y portugués** (ES · EN · PT, arriba a la derecha). Por defecto usa el idioma del navegador y recuerda tu elección; `?lang=pt` lo fuerza. Cambian textos, meses, formato de números (`1.234,5` en portugués) y los nombres de categorías y supuestos. Los nombres de productos de Olist sin traducción en `NAMES` y los comentarios de reseñas se muestran tal cual vienen de la base.
- **Acerca de / About Us / Sobre nós** (barra lateral, o `#about`): propósito del proyecto, proceso de punta a punta, herramientas, transparencia de datos y el aviso de que es una **demostración profesional sin fines de lucro**, sin afiliación con Olist. Edita el objeto `ABOUT` en `dashboard.html` para cambiar nombre, enlaces o añadir LinkedIn y correo (quedan ocultos mientras estén vacíos).
- Para agregar o corregir una traducción: las cadenas están en los objetos `T` (interfaz) y `NAMES` (datos de la base) de `dashboard.html`.

### Opciones de `server.py`

| Opción | Variable de entorno | Por defecto | Descripción |
|---|---|---|---|
| `--dataset {olist,demo}` | `DATASET` | `olist` | Datos reales de Olist o base ficticia |
| `--backend {sqlite,postgres}` | `DB_BACKEND` | `sqlite` | Motor de base de datos |
| `--port N` | `PORT` | `8000` | Puerto del servidor (escucha en `127.0.0.1`) |
| `--reset` | | | Regenera la base ficticia (SQLite o el esquema `exec_dash` de PostgreSQL) |

### Entorno virtual (opcional)

Solo hace falta para instalar `psycopg` (PostgreSQL).

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1        # Git Bash: source .venv/Scripts/activate
pip install -r requirements.txt
```

## Estructura

```
executive-dashboard/
├── dashboard.html              # Dashboard (web + móvil)
├── server.py                   # Servidor + API (solo librería estándar)
├── load_olist.py               # Carga el dataset público de Olist
├── requirements.txt            # Dependencias opcionales (PostgreSQL)
├── requirements-analysis.txt   # Dependencias del notebook de EDA
├── analysis/                   # EDA: eda_olist.ipynb + figures/
├── data/                       # Bases SQLite y CSV crudos (no se suben a Git)
│   └── raw/olist/              #   CSV de Kaggle
└── sql/
    ├── sqlite/                 # Motor local (por defecto)
    │   ├── 00_schema.sql       #   modelo de datos (común a ambas fuentes)
    │   ├── 01_seed_demo.sql    #   datos ficticios
    │   ├── 01_schema_seed.sql
    │   └── 02_queries.sql      #   consultas del dashboard
    └── postgres/               # Mismo modelo para PostgreSQL
        ├── 01_schema_seed.sql  #   esquema exec_dash + datos ficticios
        └── 02_queries.sql
```

## Datos reales: Olist (e-commerce de Brasil)

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): unos 100k pedidos reales de 2016–2018. Licencia CC BY-NC-SA 4.0: uso no comercial y con atribución.

1. Descarga el dataset de Kaggle y descomprime los CSV en `data/raw/olist/`.
2. `python load_olist.py` crea `data/olist.db` con el mismo modelo de datos.
3. `python server.py` y abre http://localhost:8000.

Qué se usa del dataset:

- **Ingresos** = precio + flete de cada línea de pedido (real). Se excluyen los pedidos cancelados o no disponibles.
- **Periodo**: ene-2017 a ago-2018. Los meses de los extremos tienen muy pocos pedidos.
- **Categorías**: las ~70 de Olist se agrupan en 5 macro-categorías. Cada categoría original es un "producto".
- **Actividad**: últimos pedidos y últimas reseñas de 1–2 estrellas (reales).
- **Gastos**: Olist no publica costos, así que se **modelan** con supuestos documentados en `SUPUESTOS` (`load_olist.py`): mercancía 60%, flete real, marketing 7%, comisiones 2.5% y un fijo de R$25,000 al mes.

En el dashboard, con Olist:

- KPIs extra con datos reales: **clientes únicos** y **ticket por cliente** (dataset `resumen_mensual`).
- Gastos, utilidad y margen llevan la etiqueta *Modelado*, y la dona muestra el supuesto de cada gasto (dataset `supuestos_gastos`).
- El Top 5 muestra las categorías originales de Olist con su macro-categoría.
- El **segmentador de categorías** (junto al mes) funciona como en Power BI: casillas por macro-categoría y por producto (ej. *Hogar y muebles › Muebles y decoración*), selección múltiple, grupos que se expanden y un buscador por texto que no distingue acentos. Sin nada marcado no se filtra. Aplica a los 6 KPIs y a la gráfica, resalta las categorías elegidas y filtra el Top 5.
  - Con más de una categoría o producto, *Clientes únicos* y *Ticket* se marcan como aproximados: un cliente que compró en varios se cuenta más de una vez.
  - `load_olist.py` atribuye los gastos a cada producto: la parte variable con su precio y flete reales, y el costo fijo según su participación en los ingresos (datasets `resumen_categoria`, `gastos_por_categoria_ingreso`, `resumen_producto` y `gastos_por_producto`). Con la base ficticia, los gastos se prorratean según los ingresos.
- **Experiencia del cliente (datos reales):** tres KPIs extra (*Entregas a tiempo*, *Calificación media*, *Días de entrega*), un gráfico de % de entregas tardías vs. calificación, una tabla de cumplimiento por estado y una sección **Insights** calculada con los datos. Se alimentan de `entregas_mensual`, `entregas_estado` y `recompra`. Se calculan por pedido, así que **no usan el filtro de categorías** (el dashboard lo indica). Para tenerlos hay que volver a correr `python load_olist.py`, que ahora también carga la tabla `fact_pedidos`.
- Es un dataset de solo lectura, así que el botón *Simular venta* se oculta.

## Análisis exploratorio (EDA)

[analysis/eda_olist.ipynb](analysis/eda_olist.ipynb) documenta el proceso analítico sobre los datos reales de Olist: auditoría de calidad, reglas de limpieza (con filas afectadas), ventas, categorías, geografía, entregas vs. reseñas, recompra y pagos, y cierra con insights y recomendaciones. Las gráficas quedan en [analysis/figures/](analysis/figures/).

Titulares: el 8% de pedidos entregados tarde baja la calificación de 4.29 a 2.57 y genera el 34% de las reseñas negativas; solo el 3% de los clientes recompra; el crecimiento se estanca desde abr-2018.

```bash
pip install -r requirements-analysis.txt
jupyter lab analysis/eda_olist.ipynb      # requiere los CSV en data/raw/olist/
```

## Cómo fluye la data

```
SQLite / PostgreSQL  →  sql/<motor>/02_queries.sql  →  server.py (/api/dashboard)  →  dashboard.html
```

Cada bloque `-- name: <clave>` de `02_queries.sql` es un dataset del JSON:

| Dataset | Columnas |
|---|---|
| `ingresos_categoria` | mes, categoria, ingresos |
| `gastos_categoria` | mes, categoria, gastos |
| `ingresos_producto` | mes, producto, categoria, ingresos |
| `actividad` | ts, tipo, titulo, detalle |
| `entregas_mensual` *(opcional, Olist)* | mes, entregados, tardias, dias_total, resenas, estrellas, negativas, resenas_tarde, estrellas_tarde, negativas_tarde |
| `entregas_estado` *(opcional, Olist)* | estado, pedidos, ingresos, entregados, tardias, dias_prom |
| `recompra` *(opcional, Olist)* | clientes, recompradores |

El navegador calcula los KPIs (ingresos, gastos, utilidad, margen y sus variaciones). `kpis_mensuales` (y `GET /api/kpis`) calcula lo mismo en SQL para validar.

## API

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/api/dashboard` | Todos los datasets + `meta` (motor) |
| GET | `/api/kpis` | KPIs mensuales calculados en SQL |
| POST | `/api/simular-venta` | Inserta una venta aleatoria (solo base ficticia) |

## Usar PostgreSQL

PostgreSQL es gratuito. Puedes instalarlo en tu PC ([postgresql.org/download](https://www.postgresql.org/download/)) o usar el plan gratuito de un servicio en la nube como [Neon](https://neon.tech) o [Supabase](https://supabase.com).

1. `pip install -r requirements.txt` (instala `psycopg`).
2. Indica cómo conectarse, con **una** de estas dos opciones:
   - `DATABASE_URL`: la cadena de conexión completa. Es lo que entregan Neon y Supabase.
   - Las variables estándar de PostgreSQL: `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER` y `PGPASSWORD`.
3. `python server.py --backend postgres`

```powershell
$env:DATABASE_URL = "postgresql://usuario:clave@localhost:5432/postgres"
python server.py --backend postgres
```

La primera vez, `server.py` crea el esquema `exec_dash` y lo llena con 24 meses de datos ficticios ([sql/postgres/01_schema_seed.sql](sql/postgres/01_schema_seed.sql)). En la barra lateral aparece *Conectado · PostgreSQL · datos ficticios* y *+ Simular venta* inserta ventas en la base.

- `--reset` borra y recrea el esquema `exec_dash` (solo ese esquema, el resto de la base no se toca).
- Con PostgreSQL se usan siempre los datos ficticios. `--dataset` solo aplica a SQLite.
- No guardes la contraseña en el código ni en Git. `.env` ya está en `.gitignore`.

## Modo demo

Si abres `dashboard.html` con doble clic (sin servidor), usa datos de muestra generados en el navegador con la misma forma que Olist e indica *Datos demo*. En este modo no aparecen las métricas de entregas ni los Insights, porque dependen de los pedidos reales. `?demo` fuerza ese modo y `?api=<url>` apunta a otra API.
