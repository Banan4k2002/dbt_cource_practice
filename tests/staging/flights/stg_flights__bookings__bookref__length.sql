{{
    config(
        severity='warn',
        warn_if='>400000'
    )
 }}
select
    b.book_ref
from {{ ref('stg_flights__bookings') }} b
join {{ ref('stg_flights__tickets') }} t
    on b.book_ref = t.book_ref
where 1 = 1
    and length(b.book_ref) > 5
