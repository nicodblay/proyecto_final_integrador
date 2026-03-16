with source as (
    select * from {{ source('main', 'customers_raw') }}
),

renamed as (
    select
        customerkey   as customer_key,
        name          as customer_name,
        city,
        state_code,
        state,
        country       as customer_country,
        continent,
        gender,
        cast(birthday as date) as birthday
    from source
)

select * from renamed
