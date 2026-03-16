with source as (
    select * from {{ source('main', 'hdi_raw') }}
),

unpivoted as (
    select country, 2016 as year, hdi_2016 as hdi_value
    from source where hdi_2016 is not null

    union all

    select country, 2017 as year, hdi_2017 as hdi_value
    from source where hdi_2017 is not null

    union all

    select country, 2018 as year, hdi_2018 as hdi_value
    from source where hdi_2018 is not null
)

select * from unpivoted
