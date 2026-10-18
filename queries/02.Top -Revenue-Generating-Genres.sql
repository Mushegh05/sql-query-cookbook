SELECT 
    genre.name AS genre_name, 
    SUM(invoice_line.unit_price * invoice_line.quantity) AS total_revenue, 
    ROUND(AVG(invoice_line.unit_price), 2) AS average_track_price 
FROM track 
JOIN genre ON genre.genre_id = track.genre_id 
JOIN invoice_line ON track.track_id = invoice_line.track_id 
GROUP BY genre.genre_id, genre.name 
ORDER BY total_revenue DESC;