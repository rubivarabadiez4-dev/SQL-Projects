--Revenue By Category

SELECT
    p.product_category_name as product_category,
    round(sum(oi.price)::numeric,2) as total_sales,
    round((sum(oi.price)::numeric / (SELECT sum(price)::numeric FROM order_items)) * 100,2) as percentage_contribution
FROM
    products as p
INNER JOIN
    order_items as oi on oi.product_id = p.product_id
WHERE
    p.product_category_name is not null
GROUP BY
    p.product_category_name
ORDER BY
    total_sales desc;