select
    concat(e.first_name, ' ', e.last_name) as employee,
    d.year,
    round(sum(f.net_amount), 2) as revenue
from main_warehouse.fact_sales as f
join main_warehouse.dim_employee as e
    on f.employee_key = e.employee_key
join main_warehouse.dim_date as d
    on f.order_date_key = d.date_key
group by e.first_name, e.last_name, d.year
order by d.year, revenue desc, employee
