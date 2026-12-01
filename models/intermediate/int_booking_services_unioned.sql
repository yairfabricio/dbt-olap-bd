SELECT * FROM {{ ref('stg_c__booking_services') }}
UNION ALL
SELECT * FROM {{ ref('stg_t__booking_services') }}