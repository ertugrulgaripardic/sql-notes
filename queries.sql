-- Practice queries for the schema in schema.sql (PostgreSQL).

-- 1. JOIN: orders with the customer name
SELECT o.id, c.name, o.state, o.created_at
FROM orders o
JOIN customers c ON c.id = o.customer_id
ORDER BY o.created_at DESC;

-- 2. LEFT JOIN: customers who have never ordered (anti-join)
SELECT c.id, c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;

-- 3. Aggregate: revenue per customer for paid and shipped orders
SELECT c.name,
       count(DISTINCT o.id)               AS orders,
       sum(oi.quantity * oi.unit_price)   AS revenue
FROM customers c
JOIN orders o       ON o.customer_id = c.id AND o.state IN ('paid', 'shipped')
JOIN order_items oi ON oi.order_id = o.id
GROUP BY c.name
ORDER BY revenue DESC;

-- 4. HAVING: categories with more than 5 units sold
SELECT p.category, sum(oi.quantity) AS units
FROM order_items oi
JOIN products p ON p.id = oi.product_id
GROUP BY p.category
HAVING sum(oi.quantity) > 5;

-- 5. CTE: average order value, then orders above average
WITH order_totals AS (
    SELECT order_id, sum(quantity * unit_price) AS total
    FROM order_items
    GROUP BY order_id
)
SELECT ot.order_id, ot.total
FROM order_totals ot
WHERE ot.total > (SELECT avg(total) FROM order_totals)
ORDER BY ot.total DESC;

-- 6. Window function: rank customers by revenue inside each city
SELECT city, name, revenue,
       rank() OVER (PARTITION BY city ORDER BY revenue DESC) AS rank_in_city
FROM (
    SELECT c.city, c.name, sum(oi.quantity * oi.unit_price) AS revenue
    FROM customers c
    JOIN orders o       ON o.customer_id = c.id
    JOIN order_items oi ON oi.order_id = o.id
    GROUP BY c.city, c.name
) t;

-- 7. Window function: running total of daily order counts
SELECT d::date AS day,
       count(o.id) AS orders,
       sum(count(o.id)) OVER (ORDER BY d::date) AS running_total
FROM generate_series(current_date - 6, current_date, interval '1 day') d
LEFT JOIN orders o ON o.created_at::date = d::date
GROUP BY d::date
ORDER BY day;

-- 8. Latest order per customer (DISTINCT ON is PostgreSQL specific)
SELECT DISTINCT ON (customer_id) customer_id, id, state, created_at
FROM orders
ORDER BY customer_id, created_at DESC;

-- 9. Conditional aggregation: orders per state in one row
SELECT count(*) FILTER (WHERE state = 'pending')   AS pending,
       count(*) FILTER (WHERE state = 'paid')      AS paid,
       count(*) FILTER (WHERE state = 'shipped')   AS shipped,
       count(*) FILTER (WHERE state = 'cancelled') AS cancelled
FROM orders;

-- 10. Execution plan: does the query use the (state, created_at) index?
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, customer_id
FROM orders
WHERE state = 'pending'
  AND created_at > now() - interval '1 day';
-- Look at: scan type, estimated vs actual rows, Buffers shared hit/read, Execution Time.
