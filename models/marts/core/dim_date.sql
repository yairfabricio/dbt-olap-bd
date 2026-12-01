{{ config(materialized='table') }}

WITH date_spine AS (
    SELECT
        generate_series(
            '2020-01-01'::date,
            '2030-12-31'::date,
            '1 day'::interval
        )::date AS date_day
)

SELECT
    -- Clave subrogada entera formato YYYYMMDD (ej. 20261128)
    TO_CHAR(date_day, 'YYYYMMDD')::int AS date_key,
    date_day AS full_date,
    EXTRACT(YEAR FROM date_day)::int AS year,
    EXTRACT(QUARTER FROM date_day)::int AS quarter,
    'Q' || EXTRACT(QUARTER FROM date_day)::text AS quarter_name,
    EXTRACT(MONTH FROM date_day)::int AS month,
    CASE EXTRACT(MONTH FROM date_day)::int
        WHEN 1 THEN 'Enero'
        WHEN 2 THEN 'Febrero'
        WHEN 3 THEN 'Marzo'
        WHEN 4 THEN 'Abril'
        WHEN 5 THEN 'Mayo'
        WHEN 6 THEN 'Junio'
        WHEN 7 THEN 'Julio'
        WHEN 8 THEN 'Agosto'
        WHEN 9 THEN 'Septiembre'
        WHEN 10 THEN 'Octubre'
        WHEN 11 THEN 'Noviembre'
        WHEN 12 THEN 'Diciembre'
    END AS month_name,
    TO_CHAR(date_day, 'YYYY-MM') AS year_month,
    EXTRACT(DAY FROM date_day)::int AS day,
    EXTRACT(ISODOW FROM date_day)::int AS day_of_week,
    CASE EXTRACT(ISODOW FROM date_day)::int
        WHEN 1 THEN 'Lunes'
        WHEN 2 THEN 'Martes'
        WHEN 3 THEN 'Miércoles'
        WHEN 4 THEN 'Jueves'
        WHEN 5 THEN 'Viernes'
        WHEN 6 THEN 'Sábado'
        WHEN 7 THEN 'Domingo'
    END AS day_name,
    EXTRACT(ISODOW FROM date_day) IN (6, 7) AS is_weekend
FROM date_spine

UNION ALL

-- Miembro desconocido (-1) 
SELECT
    -1 AS date_key,
    NULL::date AS full_date,
    -1 AS year,
    -1 AS quarter,
    'Desconocido' AS quarter_name,
    -1 AS month,
    'Desconocido' AS month_name,
    'Desconocido' AS year_month,
    -1 AS day,
    -1 AS day_of_week,
    'Desconocido' AS day_name,
    FALSE AS is_weekend