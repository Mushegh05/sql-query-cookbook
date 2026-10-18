SELECT 
    track.name AS track_name, 
    genre.name AS genre_name, 
    milliseconds 
FROM track 
JOIN genre ON track.genre_id = genre.genre_id 
WHERE 
    (milliseconds, track.genre_id) IN (SELECT MAX(milliseconds), track.genre_id FROM track GROUP BY track.genre_id) OR
    (milliseconds, track.genre_id) IN (SELECT MIN(milliseconds), track.genre_id FROM track GROUP BY track.genre_id) 
ORDER BY track.genre_id, milliseconds;