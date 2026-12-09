{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'append',
        tags = ['bookings']
    )
}}
select
    book_ref,
    book_date,
    {{ kopeck_to_ruble('total_amount') }} as total_amount
from {{ source('demo_src', 'bookings') }}
{% if is_incremental() %}
where 1 = 1
    and ('0x' || book_ref)::bigint > (select max(('0x' || book_ref)::bigint) from {{ this }})
{% endif %}
