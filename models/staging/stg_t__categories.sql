with source_cat as (
    select name from {{ source('fdw_bd2', 'api_servicecategory') }}
)
select upper(trim(name)) as name 
from
source_cat