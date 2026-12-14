select
    id                          as product_id,
    product_code,
    product_name,
    description,
    supplier_ids,
    standard_cost,
    list_price,
    reorder_level,
    target_level,
    quantity_per_unit,
    discontinued,
    minimum_reorder_quantity,
    category,
    attachments
from {{ source('raw', 'products') }}