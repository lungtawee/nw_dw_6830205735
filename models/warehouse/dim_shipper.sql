select
    0 as shipper_key,
    cast(null as bigint) as shipper_id,
    'Unknown' as shipper_company,
    current_timestamp as insertion_timestamp

union all

select
    row_number() over (order by shipper_id) as shipper_key,
    shipper_id,
    shipper_company,
    current_timestamp as insertion_timestamp
from {{ ref('stg_shippers') }}
