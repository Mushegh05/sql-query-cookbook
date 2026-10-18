SELECT 
    track.track_id,
    track.name,
    SUM(invoice_line.quantity * invoice_line.unit_price) AS revenue
FROM invoice_line
JOIN track ON track.track_id = invoice_line.track_id
GROUP BY track.track_id, track.name
ORDER BY revenue DESC
LIMIT 10;