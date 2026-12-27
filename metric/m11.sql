select
    count(*)
from (
    select
        *
    from `rumah-aya.flin.payments`
    where true
    qualify row_number() over(
        partition by payment_id
        order by ingested_at desc
    ) > 1
)
