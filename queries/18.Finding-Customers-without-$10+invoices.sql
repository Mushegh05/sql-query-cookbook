SELECT 
    (customer.first_name || ' ' || customer.last_name) AS customer_name 
FROM customer 
WHERE NOT EXISTS (SELECT 1 FROM invoice WHERE invoice.customer_id = customer.customer_id AND invoice.total > 10);