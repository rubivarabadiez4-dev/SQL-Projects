--Shipping Delays By Sellers

SELECT
    oi.seller_id,
    o.order_status,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    o.order_estimated_delivery_date - o.order_delivered_customer_date as days_difference,
    CASE
        when o.order_estimated_delivery_date - o.order_delivered_customer_date < 0 then 'Delayed Shipping'
        ELSE 'On Time Delivery'
    end as Delivery_Status
FROM
    order_items as oi
INNER JOIN
    orders as o on o.order_id = oi.order_id
WHERE
    o.order_status not in ('shipped', 'unavailable', 'invoiced', 'created', 'approved', 'processing', 'canceled')
ORDER BY
    days_difference;