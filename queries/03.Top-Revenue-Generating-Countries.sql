SELECT 
    billing_country AS country, 
    SUM(total) AS revenue, 
    ROUND(AVG(total), 2) AS average_order_size 
FROM invoice 
GROUP BY country 
ORDER BY revenue DESC;