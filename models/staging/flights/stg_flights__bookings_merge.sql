{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'merge',
        merge_update_columns = ['total_amount'],
        on_schema_change = 'sync_all_columns',
        unique_key = ['book_ref'],
        tags = ['bookings']
    )
}}
select
    book_ref,
    book_date,
    total_amount
from {{ source('demo_src', 'bookings') }}
{% if is_incremental() %}
where 1 = 1
    and book_date > (select max(book_date) from {{ source('demo_src', 'bookings') }} ) - interval '97 day'
{% endif %}
