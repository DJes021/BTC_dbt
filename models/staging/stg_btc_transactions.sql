-- Ephemeral models crear vistas no materializadas para poder usarse en las CTE,
-- sin estar en la BBDD de Snowflake

{{
  config(
    materialized = 'ephemeral'
    )
}}

select
*
from {{ ref('stg_btc_outputs') }}

where is_coinbase = false

-- EXECUTION

-- dbt run -m stg_btc_transactions.sql --debug