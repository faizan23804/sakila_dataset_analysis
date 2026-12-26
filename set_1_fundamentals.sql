-- =============================================================
-- Set 1: SQL Fundamentals  |  Sakila database  |  PostgreSQL
-- =============================================================

-- Explore the tables: preview 30 rows of each before querying.
SELECT * FROM film LIMIT 30;
SELECT * FROM customer LIMIT 30;
SELECT * FROM rental LIMIT 30;
SELECT * FROM inventory LIMIT 30;
SELECT * FROM film_category LIMIT 30;
SELECT * FROM category LIMIT 30;
SELECT * FROM store LIMIT 30;
SELECT * FROM payment LIMIT 30;


-- Q1: Return all PG-13 films with a rental rate of 2.99 or lower.
SELECT *
FROM film
WHERE rating = 'PG-13'
  AND rental_rate <= 2.99;


-- Q2: Return all films that have deleted scenes (search inside an array column).
SELECT title, release_year
FROM film
WHERE 'Deleted Scenes' = ANY(special_features);


-- Q3: Return all active customers.
SELECT customer_id, first_name, last_name, email
FROM customer
WHERE active = 1
ORDER BY customer_id;


-- Q4: Return the customer name for every rental made on 26 July 2005.
SELECT CONCAT(c.first_name, ' ', c.last_name) AS full_name
FROM customer AS c
JOIN rental AS r ON c.customer_id = r.customer_id
WHERE r.rental_date::date = '2005-07-26';


-- Q5: Return each customer who rented on 26 July 2005, listed only once.
SELECT DISTINCT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS full_name
FROM customer AS c
JOIN rental AS r ON c.customer_id = r.customer_id
WHERE r.rental_date::date = '2005-07-26'
ORDER BY full_name;


-- Q6: Count the distinct last names among customers.
SELECT COUNT(DISTINCT last_name) AS distinct_last_names
FROM customer;


-- Q7: Count the rentals made on each day.
SELECT rental_date::date AS rental_day, COUNT(*) AS rentals
FROM rental
GROUP BY rental_day
ORDER BY rental_day;


-- Q8: Find the busiest day in the business.
SELECT rental_date::date AS rental_day, COUNT(*) AS rentals
FROM rental
GROUP BY rental_day
ORDER BY rentals DESC
LIMIT 1;


-- Q9: Return all Sci-Fi films in the catalog.
SELECT f.title
FROM film AS f
JOIN film_category AS fc ON f.film_id = fc.film_id
JOIN category AS c ON fc.category_id = c.category_id
WHERE c.name = 'Sci-Fi'
ORDER BY f.title;


-- Q10: Count the movies rented by every customer, including those with none.
SELECT c.customer_id,
       CONCAT(c.first_name, ' ', c.last_name) AS full_name,
       COUNT(r.rental_id) AS rented_movies
FROM customer AS c
LEFT JOIN rental AS r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY rented_movies DESC;


-- Q11: List films to discard (fewer than 5 lifetime rentals).
-- LEFT JOINs keep films that have never been stocked or rented.
SELECT f.film_id, f.title,
       COUNT(DISTINCT i.inventory_id) AS copies,
       COUNT(r.rental_id) AS lifetime_rentals
FROM film AS f
LEFT JOIN inventory AS i ON f.film_id = i.film_id
LEFT JOIN rental AS r ON i.inventory_id = r.inventory_id
GROUP BY f.film_id, f.title
HAVING COUNT(r.rental_id) < 5
ORDER BY lifetime_rentals, f.title;


-- Q12: List customers who have not returned a movie.
SELECT CONCAT(c.first_name, ' ', c.last_name) AS full_name,
       c.email, r.rental_date, f.title
FROM customer AS c
JOIN rental AS r ON c.customer_id = r.customer_id
JOIN inventory AS i ON r.inventory_id = i.inventory_id
JOIN film AS f ON i.film_id = f.film_id
WHERE r.return_date IS NULL
ORDER BY f.title;


-- Q13: Show how much money Store 1 makes each day.
-- A sale belongs to the store that owns the rented copy.
SELECT i.store_id,
       p.payment_date::date AS payment_day,
       SUM(p.amount) AS total_revenue
FROM payment AS p
JOIN rental AS r ON p.rental_id = r.rental_id
JOIN inventory AS i ON r.inventory_id = i.inventory_id
WHERE i.store_id = 1
GROUP BY i.store_id, payment_day
ORDER BY payment_day;