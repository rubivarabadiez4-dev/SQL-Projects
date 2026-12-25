# I. Introduction
This is a data analysis to provide insights for an Amazon Ecommerce Sales. This project explores the in demand trend of products in relation to customer segmentation, product categories and it's top performing sellers.

For SQL queries used, check all the files using the link:
[Product_Analysis](/SQL_PROJECT_AMAZON_ECOMMERCE_ANALYSIS/sql/)

# II. Background
The purpose for this analysis is to understand the market demand in different product categories and to find a way to increase the sales and profit.

## Questions that is needed to answer to thoroughly investigate the data:
In order to understand deeply the data, first analyzing the data in different branches such as customer related, product categories, seller performance and sales trend.

### Customer
1. What is the customer with the highest average order value?
2. Identify customers that has canceled orders.
3. Identify repeating customers but ordered less than 3.
4. Determine the top customers in terms of purchases by state.
### Products
1. What are the best product catergory by state in terms of sales?
2. Identify the total sales and orders for each product category.
3. What are the best product in terms of sales?
4. Identify products that has the highest cancelled rate.

### Sellers
1. Identify sellers that are inactive (no sold products within 6 months) and sort them out in terms of lowest sales.
2. Determine the average delivery type for each sellers.
3. Determine the longest shipping delays by sellers.
4. Identify the top 10 sellers with their respective order status.
### Order Status
1. Determine the overall success rate of amazon ecommerce in terms of order status.
### Trends
1. Determine the monthly sales trend of amazon ecommerce.
2. Determine the yearly sales trend of amazon ecommerce.

# III. Tools Used
To analyze the amazon ecommerce data, I used the following tools:

1. **LUCID.APP:** A visual workspace to prepare data into snowflake schema.
2. **SQL:** The core for data analysis, allowing me to query the database to obtain the needed insights.
3. **POSTGRESQL:** The chosen database management system for handling the data.
4. **VISUAL STUDIO CODE:** My chosen software to execute the queries from the database.
5. **GIT & GITHUB:** Used as a platform to share my project specifically SQL scripts and queries needed for the project.
6. **CHATGPT:** To use as quick ai tool for further analyzation and graphical representaion to the query result.

# IV. Analysis
This section will be the query results to answer the questions needed to provide insights in the analysis.

First of all, data exploration followed by database creation using pgAdmin4 in order to properly store the data.

![CSV Datasets](Assets/Datasets.png)

Second, making snowflake schema to understand the connection between data relationship such as parent table and dimension table.

![Lucid Snowflake Schema](Assets/Snowflake_schema.png)

Third, creating tables is necessary to import the data from csv files into the database.

### Parent Tables
```sql
create table products
(
    product_id VARCHAR(50) primary key,
    product_category_name VARCHAR(50),
    product_name_length int,
    product_description_length int,
    product_photos_qty int,
    product_weight_g int,
    product_length_cm int,
    product_height_cm int,
    product_width_cm int
);
```

```sql
CREATE TABLE customer
(
    customer_id VARCHAR(50) primary key,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix int,
    customer_city VARCHAR(50),
    customer_state VARCHAR(10)
);
```

```sql
create table orders
(
    order_id VARCHAR(50) primary key,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp date,
    order_approved_time date,
    order_delivered_carrier_date date,
    order_delivered_customer_date date,
    order_estimated_delivery_date date,
    constraint orders_fk_customer_id foreign key (customer_id) references customer(customer_id)
);
```

### Dimension Tables
```sql
create table geolocation
(
    customer_zip_code_prefix int,
    geolocation_lat float,
    geolocation_lng float,
    geolocation_city VARCHAR(50),
    geolocation_state VARCHAR(10)
);
```

```sql
create table reviews
(
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score int,
    review_comment_title text,
    review_comment_message text,
    review_creation_date date,
    review_answer_timestamp date,
    constraint reviews_fk_order_id foreign key (order_id) references orders(order_id)
);
```

```sql
CREATE TABLE payments
(
    order_id VARCHAR(50),
    payment_sequential int,
    payment_type VARCHAR(30),
    payment_installments int,
    payment_value float,
    constraint payments_fk_order_id foreign key (order_id) references orders(order_id)
);
```

```sql
create table order_items
(
    order_id VARCHAR(50),
    order_item_id int,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date date,
    price float,
    freight_value float,
    constraint order_items_fk_order_id foreign key (order_id) references orders(order_id),
    constraint order_items_fk_product_id foreign key (product_id) references products(product_id)
);
```

Next step would be answering questions to understand deeply the data in order to provide insights for the improvement of amazon ecommerce business.

### Customer
#### 1. What is the customer with the highest average order value?
```sql
SELECT
    c.customer_id,
    count(o.order_id) as total_orders,
    round(sum(price)::numeric,2) as total_sales,
    round(sum(price)::numeric / count(o.order_id)::numeric,2)  as average_order_value
FROM
    customer as c
INNER JOIN
    orders as o
on c.customer_id = o.customer_id
INNER JOIN
    order_items as oi
on oi.order_id = o.order_id
GROUP BY
    c.customer_id
having
    count(o.order_id) > 5
ORDER BY
    average_order_value desc;
```

#### 2. Identify customers that has canceled orders.
```sql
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
```

#### 3. Identify repeating customers but ordered less than 3.
```sql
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
```

#### 4. Determine the top customers in terms of purchases by state.
```sql
SELECT
    *
FROM
(
    SELECT
        c.customer_id,
        c.customer_state,
        round(sum(oi.price)::numeric, 2) as total_purchase,
        dense_rank() OVER(PARTITION BY c.customer_state ORDER BY sum(price) desc) as customer_rank_by_state
    FROM
        customer as c
    INNER JOIN
        orders as o on o.customer_id = c.customer_id
    INNER JOIN
        order_items as oi on oi.order_id = o.order_id
    GROUP BY
        c.customer_id, c.customer_state
)
WHERE
    customer_rank_by_state <= 5;
```

### Products
#### 1. What are the best product catergory by state in terms of sales?
```sql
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
```

#### 2. Identify the total sales and orders for each product category.
```sql
SELECT
    p.product_category_name as product_category,
    round(sum(oi.price)::numeric,2) as total_sales,
    count(o.order_id) as total_orders,
    round((sum(oi.price)::numeric / (SELECT sum(price)::numeric FROM order_items)) * 100,2) as percentage_contribution
FROM
    products as p
INNER JOIN
    order_items as oi on oi.product_id = p.product_id
INNER JOIN
    orders as o on o.order_id = oi.order_id
WHERE
    p.product_category_name is not null
GROUP BY
    p.product_category_name
ORDER BY
    total_sales desc;
```

#### 3. What are the best product in terms of sales?
```sql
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
```

#### 4. Identify products that has the highest cancelled rate.
```sql
with top_3_cancelled_products as
(
    SELECT
        *
    FROM
    (
        SELECT
            p.product_id,
            p.product_category_name,
            count(o.order_id) as total_returned,
            dense_rank() OVER(ORDER BY count(o.order_id) desc) as rank_returned
        FROM
            products as p
        INNER JOIN
            order_items as oi on oi.product_id = p.product_id
        INNER JOIN
            orders as o on o.order_id = oi.order_id
        WHERE
            o.order_status = 'canceled'
        GROUP BY
            p.product_id, p.product_category_name
    )
    WHERE rank_returned <= 3
)

SELECT
    tcp.product_id,
    tcp.product_category_name,
    tcp.total_returned,
    count(o.order_id) as total_orders,
    round(tcp.total_returned::numeric / count(o.order_id)::numeric * 100, 2) as percent_returned
FROM
    top_3_cancelled_products as tcp
INNER JOIN
    products as p on p.product_id = tcp.product_id
INNER JOIN
    order_items as oi on oi.product_id = p.product_id
INNER JOIN
    orders as o on o.order_id = oi.order_id
GROUP BY
    tcp.product_id, tcp.product_category_name, tcp.total_returned
ORDER BY
    percent_returned desc;
```
Additional query to identify the reviews from the products that has the highest cancelled rate.
```sql
SELECT
    p.product_id,
    r.review_comment_message
FROM
    products as p
INNER JOIN
    order_items as oi on oi.product_id = p.product_id
INNER JOIN
    orders as o on o.order_id = oi.order_id
INNER JOIN
    reviews as r on r.order_id = o.order_id
WHERE
    p.product_id IN
    ('ee54bc9ad38ada9c4692f91362601c9e', '7d4f932dd4fa16256c20de073329eacc',
    '3db0b74faf0d26a6b252528659d6b849', 'ed08ea04c92f5f434c2362f7310fb328'
    '59c6d60f81179f563785a48de25532b9', '8397dc503d1a0c2ac7422701884de5a6',
    'c3a52053718435a35e070b991ff546ec', '3ea32f63a6aaf8d467e543dedf434ee7',
    '99b4367cf2228c8a86922a0649bee6b8', '5c3eaf54e8ee5d5378765ff16df7640b',
    '66b1f09e746c05761bcaccf6339bde8d', '1c42962612d557f85753b24c2b97070f',
    '75f3ef6a5cb0f2d5aeef15925f0ccf69', '49f19939bc5c8639e06c36d3bf01ee98',
    '1b43b0a6105ffaa6dae01356daec2657')
ORDER BY
    p.product_id;
```

### Sellers
#### 1. Identify sellers that are inactive (no sold products within 6 months) and sort them out in terms of lowest sales.
Initial query to identify the latest ordered date of all products.
```sql
SELECT
    max(order_approved_time)
from
    orders;
```

```sql
with inactive_sellers as
(
    SELECT
        *
    FROM
    (
        SELECT
            oi.seller_id,
            o.order_approved_time,
            '2018-09-03'::date - o.order_approved_time as difference
        FROM
            order_items as oi
        INNER JOIN
            orders as o on o.order_id = oi.order_id
    )
    where
        difference > 180
    order BY
        difference
)

SELECT
    ins.seller_id,
    round(sum(oi.price)::numeric, 2) as total_sales
from
    inactive_sellers as ins
INNER JOIN
    order_items as oi on oi.seller_id = ins.seller_id
GROUp BY
    ins.seller_id
order BY
    total_sales;
```

#### 2. Determine the average delivery type for each sellers.
```sql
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
```

#### 3. Determine the longest shipping delays by sellers.
```sql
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
```

#### 4. Identify the top 10 sellers with their respective order status.
```sql
with top_10_sellers as
(
    SELECT
        *
    FROM
    (
        SELECT
            seller_id,
            round(sum(price)::numeric, 2) as total_sales,
            dense_rank() over(ORDER BY round(sum(price)::numeric, 2) desc) as sales_rank
        FROM
            order_items as oi
        INNER JOIN
            orders as o on o.order_id = oi.order_id
        WHERE
            o.order_status in ('delivered', 'canceled')
        GROUP BY
            seller_id
        ORDER BY
            total_sales DESC
    )
    WHERE
        sales_rank <= 10
)

SELECT
    ts.seller_id,
    o.order_status,
    count(order_status) as order_type,
    round((count(order_status)::numeric / sum(count(order_status)::numeric) over(partition by ts.seller_id)) * 100, 2) as order_type_percentage
FROM
    top_10_sellers as ts
INNER JOIN
    order_items as oi on oi.seller_id = ts.seller_id
INNER JOIN
    orders as o on o.order_id = oi.order_id
WHERE
    o.order_status in ('delivered', 'canceled')
GROUP BY
    ts.seller_id, o.order_status
order BY
    seller_id;
```

### Order Status
#### 1. Determine the overall delivery success rate of amazon ecommerce in terms of order status.
```sql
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
```

### Trends
#### 1. Determine the monthly sales trend of amazon ecommerce.
```sql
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
```

#### 2. Determine the yearly sales trend of amazon ecommerce.
```sql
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
```

# V. What I Learned
1. Develop new skill in terms of building data relationship in between parent table and dimension tables using lucid.app by making snowflake schema.
2. Improve my Data Definition Language by creating tables inside the database and implementing primary and foreign keys for data integrity, to uniquely identify records, build table relationships and speed up queries.
3. Mastering the sql core concepts related to aggregations, group by, having, order, multiple joins, timestamp calculations, coalesce, window functions, subqueries and cte's.
4. Improve my critical thinking skills by giving insights base on queried data.

# VI. Conclusions & Insights
## Customer
In terms of customer, 1617b1357756262bfa56ab541c47bc16 has the highest accumulated purchases of 13440 with an average order value of 1680.
This customer's address is located at RJ state. There is no abnormality for the customer in relation to cancelled orders even
their state's location as most of the customers with canceled orders has only 1. However, 97154 out of 99441 unique customers
or around 97.7% has only ordered less than 3. This means that most of the customers are not repeating customers. In order to analyze deeply
these data, then cohort analysis is needed to observe the behavior of these customers across their lifecycle.

## Products
The best product category is health beauty as it always ranks within the top 5 product category for all the state and most of it is top 1
in terms of total sales. This also proves to the amazon ecommerce business in which health beauty ranks 1 to the total sales with a 9.26%
sales contribution and ranks 2 to the total orders. For the product id, top 1 and 2 of the products in terms of total sales still belong
to health beauty.

By ranking the products that has the most cancelled products, 15 were list down that belongs to the top 3.
Out of 15 products, there are 11 products that has 100% returned rate that belongs to different product category. Using additional
query to link down those products to the customer feedbacks and reviews, these are the reasons of cancellation:
1. Delay: 10 Counts
2. Unresponsive Seller: 9 Counts
3. No Product: 6 Counts
4. Auto Cancelled Orders: 5 Counts
5. Lacking Items: 2 Counts
6. No Stock: 2 Counts
7. Wrong & Damage Item: 1 Count
By reducing these factors, cancelled orders will be reduce while increasing the profit. As profit or sales are inversely proportional to
the cancelled orders.

## Sellers



There are different factors affecting price of cars. In order to maximize sales and income, the following factors should be considered:

### State:
Volume alone or average price alone can't be considered as main driving factor to focus on a specific state. For example, FL has the highest volume however it's average price was only rank 14. In average price, ON is the highest but rank 26 on volume. This means that increasing the volume and average price for these factor can increase the profit. As of now, the best state that should maintain it's sales are PA, IL and TN due to it's high volume and high average price of cars.

### Make & Model:
The top 3 highest selling maker of cars are Ford, Nissan and Toyota. It implies that the stocks of these cars should maintain a high level in order to maintain the sales that provide high profit.

### Seasonality:
The best months months in terms of sales are early of months of the year (January & February) and mid year (May & June). This is possibly due to the holiday promotions and mid-year promotions. In order to increase the sales for the rest of the year, strategic technique should be followed in the same way of early year and mid-year.

### Higher Price Than Average:
The highest sell-price ratio is Ford which is about 16x to it's average price even Ford is not a luxury brand. A high ratio doesn't mean a luxury brand. One thing is for sure, the buyers are more interested to the reliable brands which is also supports to the one of the highest selling maker.

### Condition & Mileage:
Base on condition and mileage, mileage has more clear trend to the average price and total sales. The queried result shows that buyers are more interested with low mileage and are willing to pay higher price for these cars. We can also conclude that selling should focus on brand new cars compared to second hand ones which has already accumulated mileage.

### Reselling:
Using vehicle identification number to determine the cars that are sold more than once. The data shows that cars that are sold more that 3x are mostly luxury cars. Out of 7, 5 are luxury maker and model which accounts of 71%. This means that reselling of luxury cars has higher volume compared to ordinary one.