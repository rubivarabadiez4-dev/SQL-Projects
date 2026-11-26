--Top 5 Customers By Purchases In Each State

SELECT
    *
FROM
(
    SELECT
        c.customer_id,
        c.customer_state,
        round(sum(oi.price)::numeric, 2) as total_purchase,
        dense_rank() OVER(PARTITION BY c.customer_state ORDER BY sum(price) desc) as customer_rank_by_state
    FROM
        customer as c
    INNER JOIN
        orders as o on o.customer_id = c.customer_id
    INNER JOIN
        order_items as oi on oi.order_id = o.order_id
    GROUP BY
        c.customer_id, c.customer_state
)
WHERE
    customer_rank_by_state <= 5;