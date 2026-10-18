SELECT 
    (e1.first_name || ' ' || e1.last_name) AS employee_name,
    COUNT(customer.customer_id) AS customer_count,
    (e2.first_name || ' ' || e2.last_name) AS manager
FROM customer 
JOIN employee e1 ON customer.support_rep_id = e1.employee_id 
JOIN employee e2 ON e1.reports_to = e2.employee_id 
GROUP BY 
    e1.employee_id,
    e1.first_name,
    e1.last_name,
    e2.first_name,
    e2.last_name
ORDER BY customer_count DESC;