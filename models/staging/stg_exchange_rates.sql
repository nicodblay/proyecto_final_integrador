with source as (
    select * from {{ source('main', 'src_exchange_rates_csv') }}
),

renamed as (
    select
        cast(date as date) as rate_date,
        currency,
        exchange           as exchange_rate
    from source
)

select * from renamed
