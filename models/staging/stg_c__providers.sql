with source_prov as (
    select * from {{ source('fdw_bd1', 'api_provider') }}
)
select
	'C' as origen_bd,
	NULLIF(TRIM(document_number),'') as ruc_limpio,
	upper (name) as name_limpio,
	upper(trim(mark)) as mark_limpio,
	upper(trim(address)) as adress_limpio,
	upper(trim(country_id)) as country_limpio,
	department_id,
	district_id,
	document_type_id,
	parent_id,
	province_id
from source_prov