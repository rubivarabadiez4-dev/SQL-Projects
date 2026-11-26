--Customer Lifetime Value

SELECT
    c.customer_id,
    sum(price) as total_purchase,
    dense_rank() OVER(ORDER BY sum(price) desc) as purchase_rank
FROM
    customer as c
INNER JOIN
    orders as o on o.customer_id = c.customer_id
INNER JOIN
    order_items as oi on oi.order_id = o.order_id
GROUP BY
    c.customer_id;