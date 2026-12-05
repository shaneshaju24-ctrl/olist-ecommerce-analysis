CREATE DATABASE olist_db;
USE olist_db;
SHOW TABLES;
SELECT COUNT(*) FROM orders;

CREATE INDEX idx_orders_order_id       ON orders (order_id(32));
CREATE INDEX idx_orders_customer_id    ON orders (customer_id(32));
CREATE INDEX idx_items_order_id        ON order_items (order_id(32));
CREATE INDEX idx_items_product_id      ON order_items (product_id(32));
CREATE INDEX idx_items_seller_id       ON order_items (seller_id(32));
CREATE INDEX idx_customers_customer_id ON customers (customer_id(32));
CREATE INDEX idx_products_product_id   ON products (product_id(32));
CREATE INDEX idx_payments_order_id     ON order_payments (order_id(32));
CREATE INDEX idx_reviews_order_id      ON order_reviews (order_id(32));
CREATE INDEX idx_sellers_seller_id     ON sellers (seller_id(32));

-- Check indexes:
SHOW INDEX FROM order_items;




-- Question 1: Show the first 10 orders.
SELECT * FROM orders LIMIT 10;


-- Question 2: How many orders are there in total?
SELECT COUNT(*) AS total_orders FROM orders;


-- Question 3: What are the different order statuses?
SELECT DISTINCT order_status FROM orders;


-- Question 4: How many orders were delivered?
SELECT COUNT(*) AS delivered_orders
FROM orders
WHERE order_status = 'delivered';


-- Question 5: How many orders were placed in 2018?
SELECT COUNT(*) AS orders_2018
FROM orders
WHERE purchase_year = 2018;


-- Question 6: Which are the 10 most expensive items sold?
SELECT order_id, product_id, price
FROM order_items
ORDER BY price DESC
LIMIT 10;


-- Question 7: What is the total revenue, average, lowest and highest price?
SELECT ROUND(SUM(price), 2) AS total_revenue,
       ROUND(AVG(price), 2) AS avg_price,
       MIN(price)           AS lowest_price,
       MAX(price)           AS highest_price
FROM order_items;


-- Question 8: How many orders are there in each status?
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Question 9: Which 5 states have the most customers?
SELECT customer_state, COUNT(*) AS customers
FROM customers
GROUP BY customer_state
ORDER BY customers DESC
LIMIT 5;


-- Question 10: How many reviews are there for each score (1 to 5)?
SELECT review_score, COUNT(*) AS reviews
FROM order_reviews
GROUP BY review_score
ORDER BY review_score DESC;


SELECT order_id, order_purchase_timestamp, delivery_days, is_late FROM orders LIMIT 10;
SHOW INDEX FROM order_items;


-- Question 11: How many orders and how much revenue in total?
SELECT COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(price), 2)     AS total_revenue
FROM order_items;


-- Question 12: What is the average order value?
SELECT ROUND(SUM(price) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM order_items;


-- Question 13: Which 10 product categories earn the most revenue?
SELECT p.product_category_name_english AS category,
       ROUND(SUM(oi.price), 2)         AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;


-- Question 14: Which 10 categories sell the most items?
SELECT p.product_category_name_english AS category,
       COUNT(*)                        AS items_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY category
ORDER BY items_sold DESC
LIMIT 10;


-- Question 15: What is the revenue in each year?
SELECT o.purchase_year,
       ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.purchase_year
ORDER BY o.purchase_year;


-- Question 16: How many orders were placed in each month of 2017?
SELECT purchase_month, COUNT(*) AS total_orders
FROM orders
WHERE purchase_year = 2017
GROUP BY purchase_month
ORDER BY purchase_month;


-- =====================================================
-- PART B: CUSTOMERS AND LOCATION
-- =====================================================

-- Question 17: Which 10 states have the most orders?
SELECT c.customer_state, COUNT(*) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC
LIMIT 10;


-- Question 18: Which 10 cities have the most customers?
SELECT customer_city,
       COUNT(DISTINCT customer_unique_id) AS customers
FROM customers
GROUP BY customer_city
ORDER BY customers DESC
LIMIT 10;


-- Question 19: Which day of the week gets the most orders?
SELECT DAYNAME(order_purchase_timestamp) AS day_name,
       COUNT(*)                          AS total_orders
FROM orders
GROUP BY WEEKDAY(order_purchase_timestamp), DAYNAME(order_purchase_timestamp)
ORDER BY WEEKDAY(order_purchase_timestamp);


-- Question 20: At which hour of the day do customers order the most?
SELECT HOUR(order_purchase_timestamp) AS hour_of_day,
       COUNT(*)                       AS total_orders
FROM orders
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- =====================================================
-- PART C: PAYMENTS
-- =====================================================

-- Question 21: How many payments and how much money for each payment type?
SELECT payment_type,
       COUNT(*)                    AS payments,
       ROUND(SUM(payment_value),2) AS total_value
FROM order_payments
GROUP BY payment_type
ORDER BY payments DESC;


-- Question 22: What is the average number of installments for each payment type?
SELECT payment_type,
       ROUND(AVG(payment_installments), 2) AS avg_installments
FROM order_payments
GROUP BY payment_type
ORDER BY avg_installments DESC;


-- Question 23: How many credit card payments used more than 6 installments?
SELECT COUNT(*) AS payments_over_6_installments
FROM order_payments
WHERE payment_type = 'credit_card'
  AND payment_installments > 6;


-- =====================================================
-- PART D: SELLERS
-- =====================================================

-- Question 24: Which 10 sellers earn the most revenue?
SELECT seller_id,
       ROUND(SUM(price), 2) AS revenue
FROM order_items
GROUP BY seller_id
ORDER BY revenue DESC
LIMIT 10;


-- Question 25: Show the same top 10 sellers with their city and state.
SELECT s.seller_id, s.seller_city, s.seller_state,
       ROUND(SUM(oi.price), 2) AS revenue
FROM order_items oi
JOIN sellers s ON oi.seller_id = s.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY revenue DESC
LIMIT 10;


-- =====================================================
-- PART E: PRICES AND REVIEWS  (subquery, CASE WHEN)
-- =====================================================

-- Question 26: How many items cost more than the average price? (subquery)
SELECT COUNT(*) AS items_above_average
FROM order_items
WHERE price > (SELECT AVG(price) FROM order_items);


-- Question 27: What % of reviews are 5 stars?
SELECT ROUND(100 * SUM(review_score = 5) / COUNT(*), 2) AS five_star_pct
FROM order_reviews;


-- Question 28: How many Good, Average and Bad reviews are there? (CASE WHEN)
-- Good = 4 or 5 stars, Average = 3 stars, Bad = 1 or 2 stars
SELECT CASE
           WHEN review_score >= 4 THEN 'Good'
           WHEN review_score = 3  THEN 'Average'
           ELSE 'Bad'
       END AS review_type,
       COUNT(*) AS reviews
FROM order_reviews
GROUP BY review_type
ORDER BY reviews DESC;


-- =====================================================
-- PART F: DELIVERY
-- =====================================================

-- Question 29: What is the average delivery time in each year?
SELECT purchase_year,
       ROUND(AVG(delivery_days), 1) AS avg_delivery_days
FROM orders
WHERE delivery_days IS NOT NULL
GROUP BY purchase_year
ORDER BY purchase_year;


-- Question 30: Which states have the highest % of late deliveries?
SELECT c.customer_state,
       ROUND(100 * AVG(o.is_late), 2) AS late_pct
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY late_pct DESC;


-- Question 31: What is the average shipping (freight) cost in each state?
SELECT c.customer_state,
       ROUND(AVG(oi.freight_value), 2) AS avg_freight
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN customers c    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY avg_freight DESC;


-- =====================================================
-- PART G: PRODUCTS
-- =====================================================

-- Question 32: Which 10 products are the heaviest?
SELECT product_id,
       product_category_name_english AS category,
       product_weight_g
FROM products
ORDER BY product_weight_g DESC
LIMIT 10;


-- Question 33: Which 10 categories have the most different products?
SELECT product_category_name_english AS category,
       COUNT(*)                      AS total_products
FROM products
GROUP BY category
ORDER BY total_products DESC
LIMIT 10;


-- Question 34: Which categories sold more than 1000 items? (HAVING)
SELECT p.product_category_name_english AS category,
       COUNT(*)                        AS items_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY category
HAVING COUNT(*) > 1000
ORDER BY items_sold DESC;


-- Question 35: Which 10 orders have the most items inside them?
SELECT order_id, COUNT(*) AS items_in_order
FROM order_items
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY items_in_order DESC
LIMIT 10;







CREATE OR REPLACE VIEW vw_sales_summary AS
SELECT o.order_id,
       o.order_status,
       o.order_purchase_timestamp,
       o.purchase_year,
       o.purchase_month,
       o.delivery_days,
       o.is_late,
       c.customer_unique_id,
       c.customer_city,
       c.customer_state,
       oi.product_id,
       p.product_category_name_english AS category,
       oi.seller_id,
       s.seller_state,
       oi.price,
       oi.freight_value,
       r.review_score
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
JOIN sellers s      ON oi.seller_id  = s.seller_id
LEFT JOIN (SELECT order_id, AVG(review_score) AS review_score
           FROM order_reviews
           GROUP BY order_id) r ON o.order_id = r.order_id;

SELECT COUNT(*) AS total_rows FROM vw_sales_summary;

