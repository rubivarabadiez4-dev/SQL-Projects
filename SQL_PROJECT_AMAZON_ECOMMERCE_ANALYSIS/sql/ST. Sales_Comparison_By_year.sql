--Sales Comparison By Year

SELECT
    EXTRACT(year from o.order_approved_time) as year_sale,
    round(sum(oi.price)::numeric, 2) as current_year_sale,
    coalesce(lag(round(sum(oi.price)::numeric, 2)) over(order by round(sum(oi.price)::numeric, 2)), 0) as previous_year_sale,
    round(((round(sum(oi.price)::numeric, 2) - lag(round(sum(oi.price)::numeric, 2)) over(order by round(sum(oi.price)::numeric, 2))) / (lag(round(sum(oi.price)::numeric, 2)) over(order by round(sum(oi.price)::numeric, 2)))) * 100, 2) as percent_change,
    count(o.order_id) as current_year_orders
FROM
    order_items as oi
INNER JOIN
    orders as o on o.order_id  = oi.order_id
GROUP BY
    year_sale
HAVING
    EXTRACT(year from o.order_approved_time) is not null;