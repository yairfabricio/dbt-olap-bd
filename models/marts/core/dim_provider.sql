{{config(materialized='table')}}
with proveedores_unicos as (
    select distinct on (coalesce(ruc_limpio,''),coalesce(name_limpio,''))
    *
    from {{ref('int_providers_unioned')}}
    where (ruc_limpio,name_limpio) is not null 
    order by coalesce(ruc_limpio,''), coalesce(name_limpio,''), origen_bd
)
select 
    {{dbt_utils.generate_surrogate_key(['ruc_limpio', 'name_limpio'])}} as provider_sk,
    ruc_limpio as document_number,
    name_limpio as name,
	mark_limpio as mark,
	adress_limpio as address,
	country_limpio as country_id,
	department_id,
	district_id ,
	document_type_id,
	parent_id,
	province_id
from proveedores_unicos
union ALL
select
    '-1' as provider_sk,
    '00000000' as document_number,
    'no name' as name,
    'no mark' as mark,
    'no address' as address,
    'no_country' as country_id,
    null::bigint as department_id,
    null::bigint as district_id,
    'no document type' as document_type_id,
    null::bigint as parent_id,
    null::bigint as province_id