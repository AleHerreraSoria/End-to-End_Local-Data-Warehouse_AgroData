# 🚜 AgroData: End-to-End Local Data Warehouse

[![DuckDB](https://img.shields.io/badge/Database-DuckDB-yellow?style=flat-square&logo=duckdb)](https://duckdb.org/)
[![SQL](https://img.shields.io/badge/Language-SQL-blue?style=flat-square)](https://en.wikipedia.org/wiki/SQL)

**Autor: Alejandro N. Herrera Soria**

**| Data Engineering Student** |

*Uniendo la gestión administrativa con la ingeniería de datos.*

Linkedin: https://www.linkedin.com/in/alejandro-nelson-herrera-soria

Este proyecto desarrolla un **Data Warehouse local** de alto rendimiento para una startup de IoT agrícola. Implementa una **Arquitectura de Medallón** (Bronze & Gold layers) utilizando **DuckDB** para transformar datos crudos de sensores en insights estratégicos.

## 🏗️ Arquitectura de la Solución

El pipeline procesa datos de sensores (temperatura, humedad, nutrientes) mediante un modelo dimensional optimizado para analítica masiva.

### 📊 Modelo de Datos (Star Schema)

![Diagrama ER](./docs/assets/der_dbeaver.png)

* **Fact Table:** `fact_mediciones` (Métricas de sensores tipadas y normalizadas).
* **Dimension Tables:** `dim_parcelas`, `dim_sensores`, `dim_tiempo`.

  ![Diagrama](./docs/assets/der_duckdb.png)

### ⚡ Tecnologías Clave

* **DuckDB:** Motor OLAP vectorial in-memory.
* **DBeaver:** Administración y visualización de esquemas.
* **SQL Moderno:** Implementación de idempotencia y validaciones de calidad (Data Quality).

---

## 📈 Business Insights Extraídos

Gracias a la consolidación en la **Capa Gold**, el sistema responde a:

1. **Estrés Térmico:** Identificación de picos críticos por tipo de cultivo.
2. **Salud del Suelo:** Evolución mensual de nitrógeno para planificación de fertilización.
3. **Auditoría de Hardware:** Detección de variabilidad y fallas en sensores IoT.

---

## 🚀 Cómo empezar

1. Clonar el repositorio.
2. Asegurarse de tener los CSVs en la ruta configurada en el script.
3. Ejecutar `dwh_agrodata_pipeline.sql` en su cliente SQL preferido (Recomendado: DBeaver con DuckDB driver).

---
