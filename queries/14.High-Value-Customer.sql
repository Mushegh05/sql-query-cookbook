WITH customer_total AS (
    SELECT 
        invoice.customer_id, 
        (customer.first_name || ' ' || customer.last_name) AS customer_name, 
        SUM(invoice.total) AS total 
    FROM invoice 
    JOIN customer ON customer.customer_id = invoice.customer_id 
    GROUP BY invoice.customer_id, customer_name)
SELECT * 
FROM customer_total 
WHERE total > (SELECT AVG(total) FROM customer_total) 
ORDER BY total DESC;