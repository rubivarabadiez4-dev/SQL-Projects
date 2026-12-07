--Parent Table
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

CREATE TABLE customer
(
    customer_id VARCHAR(50) primary key,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix int,
    customer_city VARCHAR(50),
    customer_state VARCHAR(10)
);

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

--Dimension Table
create table geolocation
(
    customer_zip_code_prefix int,
    geolocation_lat float,
    geolocation_lng float,
    geolocation_city VARCHAR(50),
    geolocation_state VARCHAR(10)
);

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

CREATE TABLE payments
(
    order_id VARCHAR(50),
    payment_sequential int,
    payment_type VARCHAR(30),
    payment_installments int,
    payment_value float,
    constraint payments_fk_order_id foreign key (order_id) references orders(order_id)
);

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


drop table products;
DROP TABLE geolocation;
drop TABLE payments;
DROP table customer;
drop table orders;
drop TABLE order_items;
drop table reviews;