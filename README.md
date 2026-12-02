# Data Warehouse OLAP - Modelo Dimensional Kimball con dbt y PostgreSQL

Pipeline de transformación ELT implementado con **dbt Core** sobre **PostgreSQL**, diseñado bajo la metodología de modelado dimensional de **Ralph Kimball** para consolidar datos transaccionales provenientes de múltiples bases de datos origen (`FDW`).

## Arquitectura del Proyecto (Medallion + Kimball)
* **Sources & Staging (`models/staging/`):** Estandarización, limpieza de tipos y renombrado de tablas provenientes de dos orígenes distintos (`fdw_bd1` y `fdw_bd2`).
* **Intermediate (`models/intermediate/`):** Consolidación de entidades mediante `UNION ALL` preservando el linaje de origen (`origen_bd`).
* **Marts / Core (`models/marts/core/`):**
  * `dim_date`, `dim_provider`, `dim_servicecategory`: Dimensiones conformadas con llaves subrogadas (`dbt_utils.generate_surrogate_key`), deduplicación controlada y manejo de miembros desconocidos (`-1`) para garantizar integridad referencial.
  * `fact_sales`: Tabla de hechos incremental (`strategy='delete+insert'`) con grano a nivel de servicio reservado (`booking_service_id`).

## Calidad de Datos y Pruebas Automatizadas
Validado mediante `dbt build` con 25 ejecuciones entre modelos y pruebas genéricas (`unique`, `not_null`, `relationships`) asegurando cero duplicados y cero llaves huérfanas entre hechos y dimensiones.

## Cómo ejecutar el proyecto localmente
1. Clonar el repositorio e instalar dependencias de dbt:
   ```bash
   cd olap_bd
   dbt deps

## Evidencia de Ejecución y Linaje de Datos (DAG)

### Grafo de Linaje en dbt Docs
![Linaje del modelo dimensional][def]

[def]: docs/dbt_lineage_dag.png