--Customers With Cancelled Orders

SELECT
    c.customer_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,
    count(o.order_status) as total_orders_canceled
FROM
    customer as c
INNER JOIN
    orders as o on o.customer_id = c.customer_id
WHERE
    o.order_status = 'canceled'
GROUP BY
    c.customer_id
ORDER BY
    total_orders_canceled desc;