--Customer That Orders Less Than 3

with less_orders as
( 
    SELECT
        c.customer_id as customer_id,
        count(oi.order_id) as total_orders,
        min(o.order_approved_time) as first_order
    FROM
        customer as c
    FULL JOIN
        orders as o on o.customer_id = c.customer_id
    FULL JOIN
        order_items as oi on oi.order_id = o.order_id
    GROUP BY
        c.customer_id
    HAVING
        count(o.order_id) < 3
)

SELECT
    lo.*,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state
FROM
    customer as c
INNER JOIN
    less_orders as lo on lo.customer_id = c.customer_id
ORDER BY
    lo.total_orders desc;