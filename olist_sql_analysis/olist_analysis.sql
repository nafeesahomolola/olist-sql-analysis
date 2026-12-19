-- Olist E-commerce Analysis (MySQL)
-- Tables were loaded from the Kaggle CSV files with the Table Data Import Wizard.
-- The reviews file was cleaned in Excel first (review_comment_tittle, review_comment_message) and re-imported.

CREATE DATABASE Olist;
USE Olist;

SELECT 'orders' AS tbl, COUNT(*) AS n FROM olist_orders_dataset
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL SELECT 'payments', COUNT(*) FROM olist_order_payments_dataset
UNION ALL SELECT 'reviews', COUNT(*) FROM olist_order_reviews_dataset
UNION ALL SELECT 'products', COUNT(*) FROM olist_products_dataset
UNION ALL SELECT 'sellers', COUNT(*) FROM olist_sellers_dataset;

SET SQL_SAFE_UPDATES = 0;
UPDATE olist_orders_dataset SET order_approved_at = NULL WHERE order_approved_at = '';
UPDATE olist_orders_dataset SET order_delivered_carrier_date = NULL WHERE order_delivered_carrier_date = '';
UPDATE olist_orders_dataset SET order_delivered_customer_date = NULL WHERE order_delivered_customer_date = '';
ALTER TABLE olist_orders_dataset
MODIFY order_purchase_timestamp DATETIME,
MODIFY order_approved_at DATETIME,
MODIFY order_delivered_carrier_date DATETIME,
MODIFY order_delivered_customer_date DATETIME,
MODIFY order_estimated_delivery_date DATETIME;
SELECT ORDER_APPROVED_AT,order_delivered_carrier_date,order_delivered_customer_date,order_purchase_timestamp,
order_estimated_delivery_date FROM 
olist_orders_dataset LIMIT 5;
SET SQL_SAFE_UPDATES = 1;

SELECT c.customer_state, 
	COUNT(*) AS total_orders FROM olist_customers_dataset c 
	INNER JOIN olist_orders_dataset o
    ON c.customer_id = o.customer_id 
    GROUP BY c.customer_state 
    ORDER BY total_orders DESC;
    
-- The translation CSV had a hidden character (BOM) in its first column name; rename it
SHOW COLUMNS FROM product_category_name_translation;
ALTER TABLE product_category_name_translation
RENAME COLUMN `ï»¿product_category_name` TO product_category_name;
SELECT * FROM product_category_name_translation LIMIT 5;

    
    -- Which product categories earn the most revenue?
SELECT pc.product_category_name_english AS category,
       COUNT(DISTINCT oi.order_id) AS orders,
       ROUND(SUM(oi.price), 2) AS revenue
FROM olist_order_items_dataset oi
INNER JOIN olist_products_dataset p
  ON oi.product_id = p.product_id
INNER JOIN product_category_name_translation pc
  ON p.product_category_name = pc.product_category_name
GROUP BY pc.product_category_name_english
ORDER BY revenue DESC
LIMIT 10;


-- How does revenue change month by month?
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.price), 2) AS revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi
  ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- month-over-month growth with a window function
WITH monthly AS (
  SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
         ROUND(SUM(oi.price), 2) AS revenue
  FROM olist_orders_dataset o
  JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
  GROUP BY month
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_month,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month) * 100, 1) AS growth_pct
FROM monthly
ORDER BY month;

-- Do late deliveries get lower review scores?
SELECT CASE
         WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
         THEN 'Late' ELSE 'On time'
       END AS delivery,
       COUNT(*) AS reviews,
       ROUND(AVG(r.review_score), 2) AS avg_score
FROM olist_orders_dataset o
JOIN olist_order_reviews_dataset r
  ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;

SELECT COUNT(*)
FROM olist_order_items_dataset oi
LEFT JOIN olist_products_dataset p
  ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- How many customers come back?
WITH customer_orders AS (
  SELECT c.customer_unique_id,
         COUNT(DISTINCT o.order_id) AS orders
  FROM olist_orders_dataset o
  JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
SELECT CASE WHEN orders = 1 THEN 'One order'
            ELSE 'Repeat (2+ orders)' END AS customer_type,
       COUNT(*) AS customers,
       ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (), 1) AS pct
FROM customer_orders
GROUP BY customer_type;