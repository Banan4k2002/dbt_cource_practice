{% set aircrafts_codes_with_flights = dbt_utils.get_column_values(
    table=ref('stg_flights__flights'),
    column='aircraft_code'
) %}

select
    *
from {{ ref('stg_flights__aircrafts') }}
where 1 = 1
    and aircraft_code in ('{{ aircrafts_codes_with_flights | join("', '") }}')