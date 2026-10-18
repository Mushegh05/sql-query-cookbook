SELECT 
    artist.name AS artist_name, 
    COUNT(DISTINCT album.album_id) AS total_albums, 
    COALESCE(SUM(invoice_line.quantity * invoice_line.unit_price), 0) AS revenue 
FROM artist 
LEFT JOIN album ON artist.artist_id = album.artist_id 
LEFT JOIN track ON album.album_id = track.album_id 
LEFT JOIN invoice_line ON invoice_line.track_id = track.track_id 
GROUP BY artist.artist_id, artist.name 
ORDER BY revenue DESC;