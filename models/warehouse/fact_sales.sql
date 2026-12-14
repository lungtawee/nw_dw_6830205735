with order_details as (
    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from {{ ref('stg_order_details') }}

    union all

    select
        source_system,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount,
        status_id,
        date_allocated,
        purchase_order_id,
        inventory_id
    from {{ ref('stg_legacy_order_details') }}
),
orders as (
    select
        source_system,
        order_id,
        employee_id,
        customer_id,
        order_date,
        shipped_date,
        shipper_id,
        paid_date
    from {{ ref('stg_orders') }}

    union all

    select
        source_system,
        order_id,
        employee_id,
        customer_id,
        order_date,
        shipped_date,
        shipper_id,
        paid_date
    from {{ ref('stg_legacy_orders') }}
)

select
    dt.date_key as order_date_key,
    c.customer_key,
    e.employee_key,
    p.product_key,
    coalesce(s.shipper_key, 0) as shipper_key,
    d.source_system,
    d.order_id,
    d.quantity,
    d.unit_price,
    d.discount,
    d.quantity * d.unit_price * (1 - d.discount) as net_amount,
    d.status_id,
    d.date_allocated,
    d.purchase_order_id,
    d.inventory_id,
    o.shipped_date,
    o.paid_date,
    current_timestamp as insertion_timestamp
from order_details as d
inner join orders as o
    on d.source_system = o.source_system
    and d.order_id = o.order_id
inner join {{ ref('dim_customer') }} as c
    on o.customer_id = c.customer_id
inner join {{ ref('dim_employee') }} as e
    on o.employee_id = e.employee_id
inner join {{ ref('dim_product') }} as p
    on d.product_id = p.product_id
inner join {{ ref('dim_date') }} as dt
    on cast(strftime(o.order_date, '%Y%m%d') as integer) = dt.date_key
left join {{ ref('dim_shipper') }} as s
    on o.shipper_id = s.shipper_id
