SELECT 
    (customer.first_name || ' ' || customer.last_name) AS customer_name,
    SUM(invoice.total) AS total_spent,
    (employee.first_name || ' ' || employee.last_name) AS support_rep_name 
FROM invoice 
JOIN customer ON invoice.customer_id = customer.customer_id 
JOIN employee ON employee.employee_id = customer.support_rep_id 
GROUP BY 
    customer.customer_id,
    customer.first_name,
    customer.last_name,
    employee.first_name,
    employee.last_name
ORDER BY total_spent DESC
LIMIT 5;