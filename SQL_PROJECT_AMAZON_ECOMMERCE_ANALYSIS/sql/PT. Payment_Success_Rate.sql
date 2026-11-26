--Payment Success Rate To All Orders

SELECT
    order_status,
    count(*) as total,
    round((count(*)::numeric / (SELECT count(order_id) FROM orders)::numeric) * 100,2) as percentage_status
FROM
    orders
GROUP BY
    order_status
order BY
    percentage_status desc;