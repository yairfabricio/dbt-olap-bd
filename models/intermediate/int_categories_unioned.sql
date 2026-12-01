select * from {{ ref('stg_c__categories') }}
union all
select * from {{ ref('stg_t__categories') }}