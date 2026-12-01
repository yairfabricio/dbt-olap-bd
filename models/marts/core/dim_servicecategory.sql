{{config(materialized='table')}}
with categorias_unicas as (
    select distinct name
    from {{ref('int_categories_unioned')}}
    where name is not null
)
select 
    {{dbt_utils.generate_surrogate_key(['name'])}} as category_sk,
    name as nombre_categoria
from categorias_unicas
union all
select 
    '-1' as category_sk,
    'no name' as nombre_categoria
