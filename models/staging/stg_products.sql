with source as (
    select * from {{ source('main', 'products_raw') }}
),

renamed as (
    select
        productkey      as product_key,
        product_name,
        brand,
        color,
        cast(trim(replace(replace(unit_cost_usd, '$', ''), ',', '')) as decimal(18,2))  as unit_cost_usd,
        cast(trim(replace(replace(unit_price_usd, '$', ''), ',', '')) as decimal(18,2)) as unit_price_usd,
        subcategorykey  as subcategory_key,
        subcategory,
        categorykey     as category_key,
        category
    from source
)

select * from renamed
