# 🌐 Proyecto Final Integrador — Global Electronics Analytics

**Materia:** Introducción a la Integración de Datos  
**Autor:** Nicolás Blanco  
**Stack:** Airbyte · MotherDuck · dbt · Metabase

---

## 📋 Descripción

Pipeline ELT end-to-end que integra dos fuentes de datos reales para análisis de ventas globales de electrónica enriquecidas con indicadores de desarrollo humano (HDI) por país.

---

## 🏗️ Arquitectura

```
CSV Fuentes
    │
    ▼
Airbyte (Extract & Load)
    │
    ▼
MotherDuck / DuckDB (Raw tables en my_db.main)
    │
    ▼
dbt (Transform)
    ├── staging/   → 6 vistas de limpieza
    └── marts/     → obt_sales_enriched (tabla final)
    │
    ▼
Metabase (Dashboard con 5 visualizaciones)
```

---

## 📂 Fuentes de Datos

### Fuente 1 — Global Electronics Retailer
| Tabla | Descripción | Filas |
|-------|-------------|-------|
| `sales_raw` | Transacciones de ventas | 62,884 |
| `customers_raw` | Clientes | 13,957 |
| `products_raw` | Productos | 2,517 |
| `src_stores_csv` | Tiendas físicas | 67 |
| `src_exchange_rates_csv` | Tipos de cambio diarios | 11,215 |

### Fuente 2 — World Economic Indicators (HDI)
| Tabla | Descripción | Filas |
|-------|-------------|-------|
| `hdi_raw` | Índice de Desarrollo Humano por país | 206 |

**Ventana analítica:** 2016–2018

---

## 🗂️ Estructura del Proyecto dbt

```
proyecto_final_integrador/
├── dbt_project.yml
├── packages.yml                  # dbt-expectations
├── models/
│   ├── staging/
│   │   ├── _sources.yml
│   │   ├── stg_sales.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_products.sql
│   │   ├── stg_stores.sql
│   │   ├── stg_exchange_rates.sql
│   │   └── stg_hdi.sql
│   └── marts/
│       ├── _marts.yml            # 11 tests de calidad
│       └── obt_sales_enriched.sql
```

---

## 🧱 Modelo Analítico — OBT

Se eligió **One Big Table (OBT)** sobre Kimball por:
- Simplicidad de consumo desde Metabase sin JOINs en tiempo de consulta
- Compatibilidad con el motor columnar de DuckDB
- Dataset de tamaño manejable (~16K filas en ventana 2016-2018)

### Columnas principales de `obt_sales_enriched`

| Columna | Descripción |
|---------|-------------|
| `order_date`, `order_year` | Fecha y año de venta |
| `product_name`, `brand`, `category` | Atributos del producto |
| `customer_country`, `continent` | Geografía del cliente |
| `store_country`, `store_state` | Geografía de la tienda |
| `revenue_usd` | Cantidad × precio unitario |
| `profit_usd` | Revenue − Cost |
| `revenue_local` | Revenue en moneda local |
| `hdi_value` | Índice HDI del país del cliente |
| `hdi_category` | Very High / High / Medium / Low |

---

## ✅ Tests de Calidad

**11 tests** sobre `obt_sales_enriched` — todos en estado **PASS**:

| Test | Columna |
|------|---------|
| `not_null` | order_number, quantity, currency_code, unit_price_usd |
| `expect_column_values_to_not_be_null` | order_number |
| `expect_column_values_to_be_between` (1–100) | quantity |
| `expect_column_values_to_be_between` (0–100k) | revenue_usd |
| `expect_column_values_to_be_between` (0–10k) | unit_price_usd |
| `expect_column_values_to_be_in_set` [2016,2017,2018] | order_year |
| `expect_column_values_to_be_in_set` [Very High, High, Medium, Low] | hdi_category |
| `expect_column_value_lengths_to_be_between` (3–3) | currency_code |

---

## 📊 Dashboard Metabase

5 visualizaciones sobre `main_marts.obt_sales_enriched`:

1. **Revenue USD por Año** — tendencia 2016–2018
2. **Revenue USD por Categoría** — mix de productos
3. **Profit USD por País de Tienda** — mapa geográfico
4. **Cantidad vendida por Continente** — distribución global
5. **Revenue USD por HDI Category** — contexto socioeconómico

---

## 🚀 Cómo reproducir el proyecto

### Requisitos previos
- Python 3.9+
- Ubuntu / WSL2
- Cuenta en MotherDuck
- Cuenta en Airbyte Cloud

### 1. Activar entorno dbt
```bash
source /home/montaner/venvs/dbt-env/bin/activate
export MOTHERDUCK_TOKEN="tu_token_aqui"
```

### 2. Instalar dependencias dbt
```bash
cd proyecto_final_integrador
dbt deps
```

### 3. Verificar conexión
```bash
dbt debug
```

### 4. Correr el pipeline completo
```bash
dbt build
```

### 5. Levantar Metabase
```bash
MB_PLUGINS_DIR=~/metabase/plugins java -jar ~/metabase/metabase.jar
```
Abrir `http://localhost:3000` y conectar a `md:my_db` con el token de MotherDuck.

---

## 🔧 Decisiones técnicas y problemas resueltos

| Problema | Solución |
|----------|----------|
| Airbyte cargó tablas con datos NULL | Recarga directa vía Python + DuckDB COPY desde Google Drive |
| Fechas en formato `M/D/YYYY` | `strptime(order_date, '%m/%d/%Y')` en stg_sales |
| Precios con `$` y comas | `replace('$','') + replace(',','')` antes del cast |
| HDI sin columna por año | UNION ALL para unpivot hdi_2016/2017/2018 |
| DuckDB no disponible en Metabase | Plugin manual: `duckdb.metabase-driver.jar` |

---

## 📦 Dependencias

```yaml
# packages.yml
packages:
  - package: calogica/dbt_expectations
    version: [">=0.10.0", "<1.0.0"]
```

---

## 📄 Entregables

- `reporte_tecnico_proyecto_final.docx` — Reporte técnico completo
- `proyecto_final_integrador/` — Proyecto dbt con todos los modelos y tests
