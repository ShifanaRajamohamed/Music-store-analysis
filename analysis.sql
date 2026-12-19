-- Music Store SQL Analysis (PostgreSQL)
-- Compatible with both schema.sql and the restored music_store_db_backup dump.

-- Q1. Who is the senior most employee based on job title?
SELECT employee_id,
       TRIM(first_name) AS first_name,
       TRIM(last_name) AS last_name,
       title,
       levels
FROM employee
ORDER BY levels DESC
LIMIT 1;

-- Q2. Which countries have the most invoices?
SELECT billing_country,
       COUNT(invoice_id) AS invoice_count
FROM invoice
GROUP BY billing_country
ORDER BY invoice_count DESC;

-- Q3. What are the top 3 values of total invoice?
SELECT invoice_id,
       customer_id,
       billing_country,
       ROUND(total::numeric, 2) AS total
FROM invoice
ORDER BY total DESC
LIMIT 3;

-- Q4. Which city has the best customers? We would like to throw a promotional
--     Music Festival in the city we made the most money. Return both the city
--     name and the sum of all invoice totals.
SELECT billing_city,
       ROUND(SUM(total)::numeric, 2) AS total_revenue
FROM invoice
GROUP BY billing_city
ORDER BY total_revenue DESC
LIMIT 1;

-- Q5. Who is the best customer? The customer who has spent the most money will
--     be declared the best customer. Return the person who spent the most money.
SELECT c.customer_id,
       TRIM(c.first_name) AS first_name,
       TRIM(c.last_name) AS last_name,
       ROUND(SUM(i.total)::numeric, 2) AS total_spent
FROM customer AS c
JOIN invoice AS i ON c.customer_id = i.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
LIMIT 1;

-- Q6. Return the email, first name, last name, and genre of all Rock music
--     listeners. Order alphabetically by email starting with A.
SELECT DISTINCT
       c.email,
       TRIM(c.first_name) AS first_name,
       TRIM(c.last_name) AS last_name,
       g.name AS genre
FROM customer AS c
JOIN invoice AS i ON c.customer_id = i.customer_id
JOIN invoice_line AS il ON i.invoice_id = il.invoice_id
JOIN track AS t ON il.track_id = t.track_id
JOIN genre AS g ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
ORDER BY c.email ASC;

-- Q7. Let's invite the artists who have written the most Rock music in our
--     dataset. Return the artist name and total track count of the top 10 Rock bands.
SELECT a.artist_id,
       a.name AS artist_name,
       COUNT(t.track_id) AS number_of_songs
FROM artist AS a
JOIN album AS al ON al.artist_id = a.artist_id
JOIN track AS t ON t.album_id = al.album_id
JOIN genre AS g ON g.genre_id = t.genre_id
WHERE g.name = 'Rock'
GROUP BY a.artist_id, a.name
ORDER BY number_of_songs DESC
LIMIT 10;

-- Q8. Return all track names that have a song length longer than the average
--     song length. Return the name and milliseconds, ordered longest first.
SELECT name,
       milliseconds
FROM track
WHERE milliseconds > (
    SELECT AVG(milliseconds)
    FROM track
)
ORDER BY milliseconds DESC;

-- Q9. Find how much amount was spent by each customer on each artist.
--     Return the customer name, artist name, and total spent.
SELECT c.customer_id,
       CONCAT(TRIM(c.first_name), ' ', TRIM(c.last_name)) AS customer_name,
       a.name AS artist_name,
       ROUND(SUM(il.unit_price * il.quantity)::numeric, 2) AS total_spent
FROM invoice AS i
JOIN customer AS c ON c.customer_id = i.customer_id
JOIN invoice_line AS il ON il.invoice_id = i.invoice_id
JOIN track AS t ON t.track_id = il.track_id
JOIN album AS al ON al.album_id = t.album_id
JOIN artist AS a ON a.artist_id = al.artist_id
GROUP BY c.customer_id, c.first_name, c.last_name, a.artist_id, a.name
ORDER BY total_spent DESC;

-- Q10. Find the most popular music genre for each country (highest number of
--      purchases). For countries where the maximum is shared, return all genres.
WITH popular_genre AS (
    SELECT c.country,
           g.name AS genre_name,
           SUM(il.quantity) AS purchases,
           RANK() OVER (
               PARTITION BY c.country
               ORDER BY SUM(il.quantity) DESC
           ) AS rank_num
    FROM invoice_line AS il
    JOIN invoice AS i ON i.invoice_id = il.invoice_id
    JOIN customer AS c ON c.customer_id = i.customer_id
    JOIN track AS t ON t.track_id = il.track_id
    JOIN genre AS g ON g.genre_id = t.genre_id
    GROUP BY c.country, g.name
)
SELECT country,
       genre_name,
       purchases
FROM popular_genre
WHERE rank_num = 1
ORDER BY country ASC, genre_name ASC;

-- Q11. Determine the customer that has spent the most on music for each country.
--      Return the country along with the top customer and total spent. For
--      countries where the top amount is shared, return all tied customers.
WITH customer_spending_by_country AS (
    SELECT c.customer_id,
           TRIM(c.first_name) AS first_name,
           TRIM(c.last_name) AS last_name,
           i.billing_country,
           ROUND(SUM(i.total)::numeric, 2) AS total_spent,
           RANK() OVER (
               PARTITION BY i.billing_country
               ORDER BY SUM(i.total) DESC
           ) AS rank_num
    FROM invoice AS i
    JOIN customer AS c ON c.customer_id = i.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, i.billing_country
)
SELECT customer_id,
       first_name,
       last_name,
       billing_country,
       total_spent
FROM customer_spending_by_country
WHERE rank_num = 1
ORDER BY billing_country ASC, total_spent DESC;

-- Q12. Who are the most popular artists by purchases?
SELECT a.artist_id,
       a.name AS artist_name,
       SUM(il.quantity) AS purchases
FROM invoice_line AS il
JOIN track AS t ON t.track_id = il.track_id
JOIN album AS al ON al.album_id = t.album_id
JOIN artist AS a ON a.artist_id = al.artist_id
GROUP BY a.artist_id, a.name
ORDER BY purchases DESC;

-- Q13. Which is the most popular song?
--      Grouped by track_id so distinct recordings sharing a title are not merged.
SELECT t.track_id,
       t.name AS song_name,
       a.name AS artist_name,
       SUM(il.quantity) AS purchases
FROM invoice_line AS il
JOIN track AS t ON t.track_id = il.track_id
JOIN album AS al ON al.album_id = t.album_id
JOIN artist AS a ON a.artist_id = al.artist_id
GROUP BY t.track_id, t.name, a.name
ORDER BY purchases DESC;

-- Q14. What are the average track prices of different genres?
SELECT g.name AS genre,
       COUNT(t.track_id) AS track_count,
       ROUND(AVG(t.unit_price)::numeric, 2) AS avg_track_price
FROM track AS t
JOIN genre AS g ON g.genre_id = t.genre_id
GROUP BY g.genre_id, g.name
ORDER BY avg_track_price DESC, g.name ASC;

-- Q15. What are the most popular countries for music purchases?
SELECT c.country,
       SUM(il.quantity) AS purchases
FROM invoice_line AS il
JOIN invoice AS i ON i.invoice_id = il.invoice_id
JOIN customer AS c ON c.customer_id = i.customer_id
GROUP BY c.country
ORDER BY purchases DESC;
