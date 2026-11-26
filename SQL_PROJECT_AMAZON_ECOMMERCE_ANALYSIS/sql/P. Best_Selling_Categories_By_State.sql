--Top 5 Best Selling Categories By State

with best_selling AS
(
    SELECT
        c.customer_state,
        p.product_category_name,
        round(sum(oi.price)::numeric, 2) as total_sales,
        dense_rank() OVER(PARTITION BY c.customer_state ORDER BY round(sum(oi.price)::numeric, 2) desc) as selling_rank
    FROM
        customer as c
    INNER JOIN
        orders as o on o.customer_id = c.customer_id
    INNER JOIN
        order_items as oi on oi.order_id = o.order_id
    INNER JOIN
        products as p on p.product_id = oi.product_id
    GROUP BY
        c.customer_state, p.product_category_name
    HAVING
        p.product_category_name is not null
    ORDER BY
        c.customer_state
)

SELECT
    *
FROM
    best_selling
where
    selling_rank <= 5;