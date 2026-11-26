--Sellers Average Delivery By Days With Total Sales

SELECT
    oi.seller_id,
    round(sum(price)::numeric, 2) as total_sales,
    count(o.order_id) as total_orders,
    round(avg(o.order_delivered_customer_date - o.order_approved_time), 0) as average_delivery_days,
    CASE
        when round(avg(o.order_delivered_customer_date - o.order_approved_time), 0) < 20 then 'Fast Delivery'
        WHEN round(avg(o.order_delivered_customer_date - o.order_approved_time), 0) < 50 then 'Normal Delivery'
        WHEN round(avg(o.order_delivered_customer_date - o.order_approved_time), 0) < 100 then 'Slow Delivery'
        ELSE 'Slowest Delivery'
    end as delivery_type
FROM
    order_items as oi
INNER JOIN
    orders as o on o.order_id = oi.order_id
GROUP BY
    oi.seller_id
HAVING
    round(avg(o.order_delivered_customer_date - o.order_approved_time), 0) is not null
ORDER BY
    average_delivery_days;