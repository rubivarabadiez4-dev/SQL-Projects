--Top Performing Sellers With Successful & Cancelled Orders

with top_10_sellers as
(
    SELECT
        *
    FROM
    (
        SELECT
            seller_id,
            round(sum(price)::numeric, 2) as total_sales,
            dense_rank() over(ORDER BY round(sum(price)::numeric, 2) desc) as sales_rank
        FROM
            order_items as oi
        INNER JOIN
            orders as o on o.order_id = oi.order_id
        WHERE
            o.order_status in ('delivered', 'canceled')
        GROUP BY
            seller_id
        ORDER BY
            total_sales DESC
    )
    WHERE
        sales_rank <= 10
)

SELECT
    ts.seller_id,
    o.order_status,
    count(order_status) as order_type,
    round((count(order_status)::numeric / sum(count(order_status)::numeric) over(partition by ts.seller_id)) * 100, 2) as order_type_percentage
FROM
    top_10_sellers as ts
INNER JOIN
    order_items as oi on oi.seller_id = ts.seller_id
INNER JOIN
    orders as o on o.order_id = oi.order_id
WHERE
    o.order_status in ('delivered', 'canceled')
GROUP BY
    ts.seller_id, o.order_status
order BY
    seller_id;