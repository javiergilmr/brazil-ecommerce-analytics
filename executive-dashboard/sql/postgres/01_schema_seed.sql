-- =====================================================================
-- Executive Dashboard · Esquema + datos ficticios (PostgreSQL)
-- Genera ~24 meses de transacciones en el esquema exec_dash.
-- server.py --backend postgres lo ejecuta solo si el esquema no existe
-- (o con --reset). También se puede correr a mano: psql -f 01_schema_seed.sql
-- Mismo modelo que sql/sqlite/00_schema.sql.
-- =====================================================================

DROP SCHEMA IF EXISTS exec_dash CASCADE;
CREATE SCHEMA exec_dash;

-- ---------- Dimensiones ----------
CREATE TABLE exec_dash.dim_categoria_ingreso (
    categoria_id SMALLINT     PRIMARY KEY,
    nombre       VARCHAR(50)  NOT NULL
);

CREATE TABLE exec_dash.dim_categoria_gasto (
    categoria_id SMALLINT     PRIMARY KEY,
    nombre       VARCHAR(50)  NOT NULL
);

CREATE TABLE exec_dash.dim_producto (
    producto_id  SMALLINT     PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    categoria_id SMALLINT     NOT NULL REFERENCES exec_dash.dim_categoria_ingreso (categoria_id)
);

-- ---------- Hechos ----------
CREATE TABLE exec_dash.fact_ingresos (
    ingreso_id   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fecha        DATE          NOT NULL,
    cliente      VARCHAR(100),
    producto_id  SMALLINT      NOT NULL REFERENCES exec_dash.dim_producto (producto_id),
    monto        NUMERIC(14,2) NOT NULL
);

CREATE TABLE exec_dash.fact_gastos (
    gasto_id     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fecha        DATE          NOT NULL,
    categoria_id SMALLINT      NOT NULL REFERENCES exec_dash.dim_categoria_gasto (categoria_id),
    categoria_ingreso_id SMALLINT REFERENCES exec_dash.dim_categoria_ingreso (categoria_id),  -- opcional: gasto atribuido a una categoría de ingreso (Olist)
    producto_id  SMALLINT      REFERENCES exec_dash.dim_producto (producto_id),                -- opcional: gasto atribuido a un producto (Olist)
    descripcion  VARCHAR(200),
    monto        NUMERIC(14,2) NOT NULL
);

CREATE TABLE exec_dash.log_actividad (
    evento_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ts           TIMESTAMPTZ   NOT NULL,
    tipo         VARCHAR(20)   NOT NULL,   -- venta | pago | cliente | reporte | resena
    titulo       VARCHAR(100)  NOT NULL,
    detalle      VARCHAR(200)
);

CREATE INDEX ix_ingresos_fecha  ON exec_dash.fact_ingresos (fecha);
CREATE INDEX ix_gastos_fecha    ON exec_dash.fact_gastos (fecha);
CREATE INDEX ix_actividad_ts    ON exec_dash.log_actividad (ts);

-- ---------- Datos de dimensiones ----------
INSERT INTO exec_dash.dim_categoria_ingreso VALUES
 (1,'Ventas'),(2,'Servicios'),(3,'Productos'),(4,'Otros');

INSERT INTO exec_dash.dim_categoria_gasto VALUES
 (1,'Personal'),(2,'Operaciones'),(3,'Marketing'),(4,'Tecnología'),(5,'Otros');

INSERT INTO exec_dash.dim_producto VALUES
 (1,'Desarrollo de Software',1),(2,'Implementaciones',1),
 (3,'Consultoría Premium',2),(4,'Soporte Técnico',2),
 (5,'Licencias',3),(6,'Hosting',3),
 (7,'Capacitación',4),(8,'Auditoría',4);

-- Pseudo-aleatorios deterministas a partir de n (hash multiplicativo): datos reproducibles.
-- ---------- Ingresos ficticios (2,920 transacciones: 4 por día durante 730 días) ----------
INSERT INTO exec_dash.fact_ingresos (fecha, cliente, producto_id, monto)
SELECT
    CURRENT_DATE - (n % 730)                                           AS fecha,
    'Cliente ' || LPAD(((n * 7) % 60 + 1)::TEXT, 2, '0')               AS cliente,
    CASE WHEN r1 < .30 THEN 1 WHEN r1 < .50 THEN 2 WHEN r1 < .64 THEN 3
         WHEN r1 < .73 THEN 4 WHEN r1 < .83 THEN 5 WHEN r1 < .88 THEN 6
         WHEN r1 < .95 THEN 7 ELSE 8 END                               AS producto_id,
    ROUND((300 + r2 * 1200) * (0.75 + 0.5 * (1 - (n % 730) / 730.0)), 2) AS monto
FROM (SELECT n,
             ((n::BIGINT * 2654435761) % 4294967296) / 4294967296.0 AS r1,
             ((n::BIGINT * 40503 + 12345) % 65536) / 65536.0        AS r2
      FROM generate_series(0, 2919) AS n) t;

-- ---------- Gastos ficticios (1,460 registros: 2 por día) ----------
INSERT INTO exec_dash.fact_gastos (fecha, categoria_id, descripcion, monto)
SELECT
    CURRENT_DATE - (n % 730)                                           AS fecha,
    CASE WHEN r1 < .42 THEN 1 WHEN r1 < .65 THEN 2 WHEN r1 < .80 THEN 3
         WHEN r1 < .90 THEN 4 ELSE 5 END                               AS categoria_id,
    'Gasto #' || n                                                     AS descripcion,
    ROUND((350 + r2 * 1500) * (0.8 + 0.4 * (1 - (n % 730) / 730.0)), 2) AS monto
FROM (SELECT n,
             ((n::BIGINT * 2246822519 + 7) % 4294967296) / 4294967296.0 AS r1,
             ((n::BIGINT * 69069 + 1013) % 65536) / 65536.0             AS r2
      FROM generate_series(0, 1459) AS n) t;

-- ---------- Actividad reciente ----------
INSERT INTO exec_dash.log_actividad (ts, tipo, titulo, detalle) VALUES
 (NOW() - INTERVAL '2 hours',  'venta',   'Nueva venta registrada',   'Cliente: TechSolutions'),
 (NOW() - INTERVAL '4 hours',  'pago',    'Pago recibido',            '$4,800 · Consultoría Premium'),
 (NOW() - INTERVAL '6 hours',  'cliente', 'Nuevo cliente',            'Global Systems Inc.'),
 (NOW() - INTERVAL '8 hours',  'reporte', 'Reporte mensual generado', 'Cierre del mes anterior'),
 (NOW() - INTERVAL '27 hours', 'venta',   'Nueva venta registrada',   'Cliente: Nova Retail');

ANALYZE exec_dash.fact_ingresos;
ANALYZE exec_dash.fact_gastos;
