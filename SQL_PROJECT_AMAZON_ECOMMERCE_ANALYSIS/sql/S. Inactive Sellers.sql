--Inactive Sellers More Than 6 Months

SELECT
    max(order_approved_time)
from
    orders;

with inactive_sellers as
(
    SELECT
        *
    FROM
    (
        SELECT
            oi.seller_id,
            o.order_approved_time,
            '2018-09-03'::date - o.order_approved_time as difference
        FROM
            order_items as oi
        INNER JOIN
            orders as o on o.order_id = oi.order_id
    )
    where
        difference > 180
    order BY
        difference
)

SELECT
    ins.seller_id,
    round(sum(oi.price)::numeric, 2) as total_sales
from
    inactive_sellers as ins
INNER JOIN
    order_items as oi on oi.seller_id = ins.seller_id
GROUp BY
    ins.seller_id
order BY
    total_sales;