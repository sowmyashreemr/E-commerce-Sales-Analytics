-- E-commerce Sales Analytics: SQL queries (Olist dataset, SQLite)

-- Q1: Monthly revenue. Revenue grew strongly through 2017 (about 0.13M in Jan to about 0.57M in May).
-- Late 2016 data is very small, so analysis should focus on 2017 onwards.
SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
       ROUND(SUM(p.payment_value), 2) AS revenue
FROM orders o
JOIN order_payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY month
ORDER BY month;

-- Q2: Month-on-month growth. Revenue more than doubled in Feb 2017 (+112.7%), then +52.7% in Mar,
-- -5.7% in Apr and +45.0% in May. Jan 2017 growth is ignored because Dec 2016 had almost no data.
WITH monthly AS (
  SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS month,
         SUM(p.payment_value) AS revenue
  FROM orders o
  JOIN order_payments p ON o.order_id = p.order_id
  WHERE o.order_status = 'delivered'
  GROUP BY month
)
SELECT month, ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly
ORDER BY month;

-- Q3: Top categories. health_beauty leads revenue (1.26M), then watches_gifts (1.21M) and bed_bath_table (1.04M).
-- watches_gifts earns almost as much from fewer items because of a higher average price (about 201 vs 130).
SELECT t.product_category_name_english AS category,
       ROUND(SUM(i.price), 2) AS revenue,
       COUNT(*) AS items_sold
FROM order_items i
JOIN products pr ON i.product_id = pr.product_id
JOIN product_category_name_translation t
  ON pr.product_category_name = t.product_category_name
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- Q4: Customers by state. SP has 40,302 customers, over 3 times more than RJ (12,384) and MG (11,259).
-- Customers are concentrated in the south-east, so marketing and delivery capacity there matter most.
SELECT customer_state, COUNT(DISTINCT customer_unique_id) AS customers
FROM customers
GROUP BY customer_state
ORDER BY customers DESC
LIMIT 10;

-- Q5: Repeat customers. Only 3.12% of customers ordered more than once.
-- Business idea: improve retention (loyalty offers, follow-ups) to grow revenue without new customers.
SELECT ROUND(100.0 * SUM(CASE WHEN n > 1 THEN 1 ELSE 0 END) / COUNT(*), 2)
       AS repeat_customer_pct
FROM (
  SELECT c.customer_unique_id, COUNT(o.order_id) AS n
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  GROUP BY c.customer_unique_id
);

-- Q6: Delivery performance. Delivered orders take 12.6 days on average and 8.1% arrive later than estimated.
SELECT ROUND(AVG(julianday(order_delivered_customer_date)
               - julianday(order_purchase_timestamp)), 1) AS avg_delivery_days,
       ROUND(100.0 * SUM(CASE WHEN order_delivered_customer_date
                              > order_estimated_delivery_date THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS late_pct
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;

-- Q7: Delivery vs reviews. Late orders average 2.57 stars vs 4.29 for on-time orders.
-- Fixing delivery delays is a clear way to improve customer satisfaction.
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'Late' ELSE 'On time' END AS delivery,
       ROUND(AVG(r.review_score), 2) AS avg_review,
       COUNT(*) AS orders
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery;

-- Q8: Payment types. Credit card is 73.9% of payments, boleto 19.0%, voucher 5.6%, debit card 1.5%.
SELECT payment_type, COUNT(*) AS payments,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM order_payments
GROUP BY payment_type
ORDER BY payments DESC;

-- Q9: Top sellers. The top seller earns 229,472.63; the top 7 sellers earn 160K to 229K each,
-- so no single seller dominates the marketplace.
SELECT seller_id, ROUND(SUM(price), 2) AS revenue,
       DENSE_RANK() OVER (ORDER BY SUM(price) DESC) AS rnk
FROM order_items
GROUP BY seller_id
ORDER BY rnk
LIMIT 10;

-- Q10: Best category per state. bed_bath_table leads in SP (478K) and RS, watches_gifts in RJ and PR,
-- health_beauty in MG and BA. Marketing and stock can be tailored by state.
WITH ranked AS (
  SELECT c.customer_state AS state,
         t.product_category_name_english AS category,
         SUM(i.price) AS revenue,
         RANK() OVER (PARTITION BY c.customer_state
                      ORDER BY SUM(i.price) DESC) AS rnk
  FROM orders o
  JOIN customers c ON o.customer_id = c.customer_id
  JOIN order_items i ON o.order_id = i.order_id
  JOIN products pr ON i.product_id = pr.product_id
  JOIN product_category_name_translation t
    ON pr.product_category_name = t.product_category_name
  GROUP BY state, category
)
SELECT state, category, ROUND(revenue, 2) AS revenue
FROM ranked WHERE rnk = 1
ORDER BY revenue DESC;