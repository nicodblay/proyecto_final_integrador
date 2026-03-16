with source as (
    select * from {{ source('main', 'sales_raw') }}
),

renamed as (
    select
        order_number,
        line_item,
        strptime(order_date, '%m/%d/%Y')::date    as order_date,
        strptime(delivery_date, '%m/%d/%Y')::date as delivery_date,
        customerkey                               as customer_key,
        storekey                                  as store_key,
        productkey                                as product_key,
        quantity,
        currency_code,
        year(strptime(order_date, '%m/%d/%Y')::date) as order_year
    from source
    where year(strptime(order_date, '%m/%d/%Y')::date) between 2016 and 2018
)

select * from renamed
