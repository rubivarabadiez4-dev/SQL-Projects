--Top 3 Cancelled Products

with top_3_cancelled_products as
(
    SELECT
        *
    FROM
    (
        SELECT
            p.product_id,
            p.product_category_name,
            count(o.order_id) as total_returned,
            dense_rank() OVER(ORDER BY count(o.order_id) desc) as rank_returned
        FROM
            products as p
        INNER JOIN
            order_items as oi on oi.product_id = p.product_id
        INNER JOIN
            orders as o on o.order_id = oi.order_id
        WHERE
            o.order_status = 'canceled'
        GROUP BY
            p.product_id, p.product_category_name
    )
    WHERE rank_returned <= 3
)

SELECT
    tcp.product_id,
    tcp.product_category_name,
    tcp.total_returned,
    count(o.order_id) as total_orders,
    round(tcp.total_returned::numeric / count(o.order_id)::numeric * 100, 2) as percent_returned
FROM
    top_3_cancelled_products as tcp
INNER JOIN
    products as p on p.product_id = tcp.product_id
INNER JOIN
    order_items as oi on oi.product_id = p.product_id
INNER JOIN
    orders as o on o.order_id = oi.order_id
GROUP BY
    tcp.product_id, tcp.product_category_name, tcp.total_returned
ORDER BY
    percent_returned desc;