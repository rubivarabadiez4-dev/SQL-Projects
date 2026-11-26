--Monthly Sales Trend

SELECT
    EXTRACT(year from o.order_approved_time) as year_sale,
    EXTRACT(month from o.order_approved_time) as month_sale,
    round(sum(oi.price)::numeric,2) as current_month_sales,
    coalesce(lag(round(sum(oi.price)::numeric,2)) over(order by EXTRACT(year from o.order_approved_time), EXTRACT(month from o.order_approved_time)), 0) as previous_month_sales
FROM
    order_items as oi
INNER JOIN
    orders as o on o.order_id = oi.order_id
GROUP BY
    year_sale, month_sale
having
    EXTRACT(month from o.order_approved_time) is not null and
    EXTRACT(year from o.order_approved_time) is not null
ORDER BY
    YEAR_sale, month_sale;