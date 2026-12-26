-- =============================================================
-- Set 2: Business Analysis  |  Sakila database  |  PostgreSQL
-- =============================================================

-- Q1: Show each customer's name, email and city, sorted by city.
SELECT c.first_name, c.last_name, c.email, ci.city
FROM customer AS c
JOIN address AS a ON c.address_id = a.address_id
JOIN city AS ci ON a.city_id = ci.city_id
ORDER BY ci.city, c.last_name;


-- Q2: Count the films in each category, highest first.
SELECT c.name, COUNT(fc.film_id) AS film_count
FROM category AS c
JOIN film_category AS fc ON c.category_id = fc.category_id
GROUP BY c.name
ORDER BY film_count DESC;


-- Q3: Find the average rental rate for each rating, rounded to 2 decimals.
SELECT rating, ROUND(AVG(rental_rate), 2) AS avg_rate
FROM film
GROUP BY rating
ORDER BY avg_rate DESC;


-- Q4: Find the total revenue of each store (by the store that owns the copy).
SELECT i.store_id, SUM(p.amount) AS total_revenue
FROM payment AS p
JOIN rental AS r ON p.rental_id = r.rental_id
JOIN inventory AS i ON r.inventory_id = i.inventory_id
GROUP BY i.store_id
ORDER BY total_revenue DESC;


-- Q5: Find customers with more than 30 rentals.
SELECT c.customer_id, c.first_name, c.last_name,
       COUNT(r.rental_id) AS total_rentals
FROM customer AS c
JOIN rental AS r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(r.rental_id) > 30
ORDER BY total_rentals DESC;


-- Q6: Count the rentals handled by each staff member.
SELECT s.staff_id, s.first_name, s.last_name,
       COUNT(r.rental_id) AS total_rentals
FROM staff AS s
JOIN rental AS r ON s.staff_id = r.staff_id
GROUP BY s.staff_id, s.first_name, s.last_name
ORDER BY total_rentals DESC;


-- Q7: Find the top 10 most rented films.
SELECT f.title, COUNT(r.rental_id) AS total_rentals
FROM film AS f
JOIN inventory AS i ON f.film_id = i.film_id
JOIN rental AS r ON i.inventory_id = r.inventory_id
GROUP BY f.film_id, f.title
ORDER BY total_rentals DESC, f.title
LIMIT 10;


-- Q8: Group films into price bands: Budget (<= 1), Standard (<= 3), Premium (> 3).
SELECT CASE
           WHEN rental_rate <= 1 THEN 'Budget'
           WHEN rental_rate <= 3 THEN 'Standard'
           ELSE 'Premium'
       END AS rental_category,
       COUNT(*) AS film_count
FROM film
GROUP BY rental_category
ORDER BY film_count DESC;


-- Q9: Segment customers by total payments:
-- Low (< 50), Medium (50 to 100), High (> 100).
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS cust_name,
       SUM(p.amount) AS total_spending,
       CASE
           WHEN SUM(p.amount) < 50 THEN 'Low Spender'
           WHEN SUM(p.amount) <= 100 THEN 'Medium Spender'
           ELSE 'High Spender'
       END AS spending_category
FROM customer AS c
JOIN payment AS p ON c.customer_id = p.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spending DESC;


-- Q10: Find actors who appear in more than 20 films.
SELECT a.actor_id,
       CONCAT(a.first_name, ' ', a.last_name) AS full_name,
       COUNT(fa.film_id) AS total_films
FROM actor AS a
JOIN film_actor AS fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name
HAVING COUNT(fa.film_id) > 20
ORDER BY total_films DESC;


-- Q11: Count returned rentals that were on time vs overdue.
-- Due date = rental date + rental_duration; unreturned rentals are excluded.
SELECT CASE
           WHEN r.return_date::date <= r.rental_date::date + f.rental_duration::int
               THEN 'Returned On Time'
           ELSE 'Overdue'
       END AS return_status,
       COUNT(*) AS total_rentals
FROM rental AS r
JOIN inventory AS i ON r.inventory_id = i.inventory_id
JOIN film AS f ON i.film_id = f.film_id
WHERE r.return_date IS NOT NULL
GROUP BY return_status;


-- Q12: Find the total revenue of each film category, highest first.
SELECT c.name AS category_name, SUM(p.amount) AS revenue
FROM category AS c
JOIN film_category AS fc ON c.category_id = fc.category_id
JOIN inventory AS i ON fc.film_id = i.film_id
JOIN rental AS r ON i.inventory_id = r.inventory_id
JOIN payment AS p ON r.rental_id = p.rental_id
GROUP BY c.name
ORDER BY revenue DESC;


-- Q13: Find films priced above the average rental rate (subquery).
SELECT title, rental_rate
FROM film
WHERE rental_rate > (SELECT AVG(rental_rate) FROM film);


-- Q14: Find actors who have never appeared in any film (anti-join).
-- An empty result means every actor has at least one film.
SELECT a.actor_id,
       CONCAT(a.first_name, ' ', a.last_name) AS full_name
FROM actor AS a
LEFT JOIN film_actor AS fa ON a.actor_id = fa.actor_id
WHERE fa.actor_id IS NULL;


-- Q15: Count active and inactive customers for each store.
SELECT store_id,
       COUNT(*) FILTER (WHERE active = 1) AS active_customers,
       COUNT(*) FILTER (WHERE active = 0) AS inactive_customers
FROM customer
GROUP BY store_id
ORDER BY store_id;


-- Q16: Find customers who spend more than the average customer (CTE).
WITH customer_spending AS (
    SELECT customer_id, SUM(amount) AS total_spending
    FROM payment
    GROUP BY customer_id
)
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS full_name,
       cs.total_spending
FROM customer AS c
JOIN customer_spending AS cs ON c.customer_id = cs.customer_id
WHERE cs.total_spending > (SELECT AVG(total_spending) FROM customer_spending)
ORDER BY cs.total_spending DESC;


-- Q17: Count Short (< 90 min), Medium (90-120) and Long (> 120) films per category.
SELECT c.name,
       CASE
           WHEN f.length < 90 THEN 'Short'
           WHEN f.length <= 120 THEN 'Medium'
           ELSE 'Long'
       END AS duration_group,
       COUNT(*) AS film_count
FROM category AS c
JOIN film_category AS fc ON c.category_id = fc.category_id
JOIN film AS f ON fc.film_id = f.film_id
GROUP BY c.name, duration_group
ORDER BY c.name, duration_group;


-- Q18: Calculate revenue for each year and month, in date order.
SELECT EXTRACT(YEAR FROM payment_date) AS pay_year,
       EXTRACT(MONTH FROM payment_date) AS pay_month,
       SUM(amount) AS total_revenue
FROM payment
GROUP BY pay_year, pay_month
ORDER BY pay_year, pay_month;


-- Q19: Find the top 5 customers by amount paid.
-- Rentals and payments are aggregated separately to avoid double counting.
WITH rental_sum AS (
    SELECT customer_id, COUNT(*) AS total_rentals
    FROM rental
    GROUP BY customer_id
),
amount_sum AS (
    SELECT customer_id, SUM(amount) AS total_spending
    FROM payment
    GROUP BY customer_id
)
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS full_name,
       rs.total_rentals, a.total_spending
FROM customer AS c
JOIN rental_sum AS rs ON c.customer_id = rs.customer_id
JOIN amount_sum AS a ON c.customer_id = a.customer_id
ORDER BY a.total_spending DESC
LIMIT 5;


-- Q20: Label categories by revenue: High (> 10,000), Medium (5,000 to 10,000),
-- otherwise Low. Include only categories with at least 50 rentals.
SELECT c.name,
       SUM(p.amount) AS total_revenue,
       COUNT(DISTINCT r.rental_id) AS num_rentals,
       CASE
           WHEN SUM(p.amount) > 10000 THEN 'High'
           WHEN SUM(p.amount) >= 5000 THEN 'Medium'
           ELSE 'Low'
       END AS performance
FROM category AS c
JOIN film_category AS fc ON c.category_id = fc.category_id
JOIN inventory AS i ON fc.film_id = i.film_id
JOIN rental AS r ON i.inventory_id = r.inventory_id
JOIN payment AS p ON r.rental_id = p.rental_id
GROUP BY c.name
HAVING COUNT(DISTINCT r.rental_id) >= 50
ORDER BY total_revenue DESC;
