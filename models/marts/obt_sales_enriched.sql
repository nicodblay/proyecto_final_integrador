with sales as (
    select * from {{ ref('stg_sales') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

stores as (
    select * from {{ ref('stg_stores') }}
),

exchange_rates as (
    select * from {{ ref('stg_exchange_rates') }}
),

hdi as (
    select * from {{ ref('stg_hdi') }}
),

joined as (
    select
        -- identifiers
        s.order_number,
        s.line_item,
        s.order_date,
        s.delivery_date,
        s.order_year,
        s.currency_code,
        cast(s.quantity as integer) as quantity,

        -- producto
        p.product_key,
        p.product_name,
        p.brand,
        p.category,
        p.subcategory,
        cast(p.unit_cost_usd as decimal(18,2))  as unit_cost_usd,
        cast(p.unit_price_usd as decimal(18,2)) as unit_price_usd,

        -- cliente
        c.customer_key,
        c.customer_name,
        c.customer_country,
        c.continent,
        c.gender,
        c.city,

        -- tienda
        st.store_key,
        st.store_country,
        st.store_state,
        st.square_meters,

        -- métricas financieras
        cast(s.quantity as integer) * cast(p.unit_price_usd as decimal(18,2)) as revenue_usd,
        cast(s.quantity as integer) * cast(p.unit_cost_usd as decimal(18,2))  as cost_usd,
        (cast(s.quantity as integer) * cast(p.unit_price_usd as decimal(18,2)))
        - (cast(s.quantity as integer) * cast(p.unit_cost_usd as decimal(18,2))) as profit_usd,

        -- tipo de cambio
        er.exchange_rate,
        cast(s.quantity as integer) * cast(p.unit_price_usd as decimal(18,2)) * cast(er.exchange_rate as decimal(18,6)) as revenue_local,

        -- HDI
        h.hdi_value,
        case
            when cast(h.hdi_value as double) >= 0.8  then 'Very High'
            when cast(h.hdi_value as double) >= 0.7  then 'High'
            when cast(h.hdi_value as double) >= 0.55 then 'Medium'
            else 'Low'
        end as hdi_category

    from sales s
    left join customers c
        on s.customer_key = c.customer_key
    left join products p
        on s.product_key = p.product_key
    left join stores st
        on s.store_key = st.store_key
    left join exchange_rates er
        on s.order_date = er.rate_date
        and s.currency_code = er.currency
    left join hdi h
        on c.customer_country = h.country
        and s.order_year = h.year
)

select * from joined
