--Top Selling Products

SELECT
    p.product_id,
    p.product_category_name,
    count(*) as total_sold,
    round(sum(price)::numeric,2)::numeric as total_sales
FROM
    products as p
INNER JOIN
    order_items as oi on p.product_id=oi.product_id
GROUP BY
    p.product_id, p.product_category_name
ORDER BY
    total_sales DESC
LIMIT 10;