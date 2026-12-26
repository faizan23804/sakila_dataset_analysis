-- =============================================================
-- Set 3: Revenue Insights  |  Sakila database  |  PostgreSQL
-- =============================================================

-- Q1: Show revenue per store alongside total revenue (window over aggregate).
SELECT i.store_id,
       SUM(p.amount) AS store_revenue,
       SUM(SUM(p.amount)) OVER () AS total_revenue
FROM payment AS p
JOIN rental AS r ON p.rental_id = r.rental_id
JOIN inventory AS i ON r.inventory_id = i.inventory_id
GROUP BY i.store_id
ORDER BY i.store_id;


-- Q2: Find the average order value per payment and average revenue per customer.
SELECT ROUND(AVG(amount), 2) AS avg_per_payment,
       ROUND(SUM(amount) / COUNT(DISTINCT customer_id), 2) AS avg_per_customer
FROM payment;


-- Q3: Find the 10 customers who have spent the most.
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS cust_name,
       SUM(p.amount) AS total_amount
FROM payment AS p
JOIN customer AS c ON p.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_amount DESC
LIMIT 10;


-- Q4: Rank film categories by revenue and by how often they are rented.
SELECT c.name,
       SUM(p.amount) AS revenue,
       COUNT(DISTINCT r.rental_id) AS total_rentals,
       RANK() OVER (ORDER BY SUM(p.amount) DESC) AS revenue_rank,
       RANK() OVER (ORDER BY COUNT(DISTINCT r.rental_id) DESC) AS rental_rank
FROM category AS c
JOIN film_category AS fc ON c.category_id = fc.category_id
JOIN inventory AS i ON fc.film_id = i.film_id
JOIN rental AS r ON i.inventory_id = r.inventory_id
LEFT JOIN payment AS p ON r.rental_id = p.rental_id
GROUP BY c.name
ORDER BY revenue_rank;


-- Q5: Show monthly revenue and month-over-month growth %.
-- Growth is NULL when the preceding calendar month has no data.
WITH monthly_revenue AS (
    SELECT DATE_TRUNC('month', payment_date) AS pay_month,
           SUM(amount) AS revenue
    FROM payment
    GROUP BY pay_month
),
with_previous AS (
    SELECT pay_month, revenue,
           CASE
               WHEN LAG(pay_month) OVER (ORDER BY pay_month)
                    = pay_month - INTERVAL '1 month'
               THEN LAG(revenue) OVER (ORDER BY pay_month)
           END AS previous_revenue
    FROM monthly_revenue
)
SELECT pay_month::date AS pay_month, revenue, previous_revenue,
       ROUND((revenue - previous_revenue)
             / NULLIF(previous_revenue, 0) * 100, 2) AS mom_growth_percent
FROM with_previous
ORDER BY pay_month;
