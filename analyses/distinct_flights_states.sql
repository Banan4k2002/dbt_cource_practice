select distinct
    status
from {{ ref('fct_flights') }}
