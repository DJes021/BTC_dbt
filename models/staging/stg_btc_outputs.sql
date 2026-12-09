-- La tabla stg_btc_outputs se configura para que sea una tabla con agregación incremental en base a la actualización del campo HASH_KEY
{{ config(  materialized = 'incremental', incremental_strategy='append')}}

with flattened_outputs as (

select

tx.hash_key,
tx.block_number,
tx.block_timestamp,
tx.is_coinbase,
f.value:address::STRING as output_address,
f.value:value::FLOAT as output_value

from {{ ref('stg_btc') }} tx,

LATERAL FLATTEN (input => outputs)f

WHERE f.value:address is not null

{% if is_incremental() %}

-- Como ya hay un where arriba, se cambia este where por and 
-- para anidar esta condición al where
-- ademas de añadir el sufijo tx. para saber que se refiere al BLOCK_TIMESTAMP 
-- de la función principal

and BLOCK_TIMESTAMP >= (select (max(BLOCK_TIMESTAMP)) from {{ this }} )

{% endif %}

)

select

hash_key,
block_number,
block_timestamp,
is_coinbase,
output_address,
output_value

from flattened_outputs

-- EXECUTION
-- dbt run -m stg_btc_outputs --debug