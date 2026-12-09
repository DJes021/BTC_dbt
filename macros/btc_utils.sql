{% macro convert_to_usd(column_name) %}

{{column_name}} * (
    -- Add data for the seed btc_usd.csv
    select 
    close_price_usd
    from {{ ref('btc_usd_max') }}
    where to_date(replace(EVENT_DATE,' UTC','')) = current_date() - 1
)

{% endmacro %}