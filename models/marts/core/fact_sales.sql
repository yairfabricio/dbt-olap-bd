{{
    config(
        materialized='incremental',
        unique_key=['origen_bd', 'booking_service_id'],
        incremental_strategy='delete+insert'
    )
}}

WITH transacciones AS (
    SELECT *
    FROM {{ ref('int_booking_services_unioned') }}
    {% if is_incremental() %}
        WHERE fecha_servicio >= (
            SELECT COALESCE(MAX(f.fecha_servicio), '1900-01-01'::date)
            FROM {{ this }} AS f
        )
    {% endif %}
)

SELECT
    {{ dbt_utils.generate_surrogate_key(['t.origen_bd', 't.booking_service_id']) }} AS sale_sk,
    COALESCE(dd.date_key, -1) AS date_sale_sk,
    COALESCE(dp.provider_sk, '-1') AS provider_sk,
    COALESCE(dc.category_sk, '-1') AS servicecategory_sk,
    t.fecha_servicio,
    t.origen_bd,
    t.booking_id,
    t.booking_service_id,
    t.name_booking,
    t.name_service,
    t.price,
    ROUND(t.price * (t.igv_p / 100.0), 2) AS igv,
    ROUND(t.price * (1 + (t.igv_p / 100.0)), 2) AS total,
    t.coin,
    t.paxs
FROM transacciones t
LEFT JOIN {{ ref('dim_date') }} dd
    ON TO_CHAR(t.fecha_servicio, 'YYYYMMDD')::INT = dd.date_key
LEFT JOIN {{ ref('dim_provider') }} dp
    ON COALESCE(t.provider_ruc, '') = COALESCE(dp.document_number, '')
    AND COALESCE(t.provider_name, '') = COALESCE(dp.name, '')
LEFT JOIN {{ ref('dim_servicecategory') }} dc
    ON t.categoria_nombre = dc.nombre_categoria