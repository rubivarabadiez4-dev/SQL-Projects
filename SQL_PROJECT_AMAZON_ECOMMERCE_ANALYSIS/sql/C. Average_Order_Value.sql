--Average Order Value Per Customer

SELECT
    c.customer_id,
    count(o.order_id) as total_orders,
    round(sum(price)::numeric,2) as total_sales,
    round(sum(price)::numeric / count(o.order_id)::numeric,2)  as average_order_value
FROM
    customer as c
INNER JOIN
    orders as o
on c.customer_id = o.customer_id
INNER JOIN
    order_items as oi
on oi.order_id = o.order_id
GROUP BY
    c.customer_id
having
    count(o.order_id) > 5
ORDER BY
    average_order_value desc;