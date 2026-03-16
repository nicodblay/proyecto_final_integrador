with source as (
    select * from {{ source('main', 'src_stores_csv') }}
),

renamed as (
    select
        storekey        as store_key,
        country         as store_country,
        state           as store_state,
        square_meters,
        cast(open_date as date) as open_date
    from source
)

select * from renamed
