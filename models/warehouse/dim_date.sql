with calendar as (
    select cast(calendar_date as date) as date_day
    from generate_series(
        date '2003-01-01',
        date '2006-12-31',
        interval 1 day
    ) as dates(calendar_date)
)

select
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    date_day,
    extract(year from date_day) as year,
    extract(quarter from date_day) as quarter,
    extract(month from date_day) as month,
    strftime(date_day, '%B') as month_name,
    extract(day from date_day) as day,
    extract(isodow from date_day) as day_of_week,
    strftime(date_day, '%A') as day_name,
    extract(isodow from date_day) in (6, 7) as is_weekend,
    current_timestamp as insertion_timestamp
from calendar
