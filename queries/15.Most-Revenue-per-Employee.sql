SELECT 
    (employee.first_name || ' ' || employee.last_name) AS employee_name, 
    SUM(invoice.total) AS revenue 
FROM invoice 
LEFT JOIN customer ON customer.customer_id = invoice.customer_id 
LEFT JOIN employee ON employee.employee_id = customer.support_rep_id 
GROUP BY customer.support_rep_id, employee.first_name, employee.last_name 
ORDER BY revenue DESC;