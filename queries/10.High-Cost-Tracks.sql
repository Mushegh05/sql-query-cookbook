SELECT 
    genre.name AS genre_name, 
    COUNT(*) AS high_cost_tracks_count 
FROM track 
JOIN genre ON track.genre_id = genre.genre_id 
WHERE track.unit_price > (SELECT AVG(unit_price) FROM track)
GROUP BY genre.genre_id, genre.name
ORDER BY high_cost_tracks_count DESC;