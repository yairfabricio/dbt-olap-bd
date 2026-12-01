WITH source_bs AS (
    SELECT * FROM {{ source('fdw_bd2', 'api_bookingservice') }}
),
source_b AS (
    SELECT * FROM {{ source('fdw_bd2', 'api_booking') }}
),
source_p AS (
    SELECT * FROM {{ source('fdw_bd2', 'api_provider') }}
),
source_sc AS (
    SELECT * FROM {{ source('fdw_bd2', 'api_servicecategory') }} -- ajusta el nombre si en sources.yml es distinto
),
pax_counts AS ( 
    SELECT booking_id, COUNT(id) AS paxs
    FROM {{ source('fdw_bd2', 'api_bookingpax') }}
    GROUP BY booking_id
)

SELECT
    'T' AS origen_bd,
    bs.id AS booking_service_id,
    bs.booking_id,
    b.date_sale AS fecha_servicio,
    UPPER(TRIM(p.document_number)) AS provider_ruc,
    UPPER(TRIM(p.name)) AS provider_name,
    UPPER(TRIM(sc.name)) AS categoria_nombre,
    COALESCE(NULLIF(TRIM(b.name), ''), 'SIN NOMBRE') AS name_booking,
    COALESCE(NULLIF(UPPER(TRIM(bs.name)), ''), 'SIN NOMBRE SERVICIO') AS name_service,
    COALESCE(bs.price, 0)::NUMERIC(12,2) AS price,
    COALESCE(bs.igv_percentage, 0) AS igv_p,
    bs.coin_id AS coin,
    COALESCE(px.paxs, 0)::SMALLINT AS paxs
FROM source_bs bs
LEFT JOIN source_b b ON bs.booking_id = b.id
LEFT JOIN source_p p ON bs.provider_id = p.id
LEFT JOIN source_sc sc ON bs.service_category_id = sc.id -- ajusta el FK (ej. category_id)
LEFT JOIN pax_counts px ON bs.booking_id = px.booking_id