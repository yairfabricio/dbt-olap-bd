select * from {{ ref('stg_c__providers') }}
union all
select * from {{ ref('stg_t__providers') }}