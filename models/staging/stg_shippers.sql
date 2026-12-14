select
    id as shipper_id,
    company as shipper_company
from {{ source('raw', 'shippers') }}
