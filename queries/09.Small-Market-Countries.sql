SELECT 
    country, 
    COUNT(*) AS number_of_customers 
FROM customer 
GROUP BY country 
HAVING COUNT(*) < 3 
ORDER BY number_of_customers DESC;