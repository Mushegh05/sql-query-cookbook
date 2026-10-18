SELECT * 
FROM (
    SELECT 
        genre.name AS genre, 
        ROUND(AVG(unit_price), 2) AS avg_unit_price 
    FROM track 
    LEFT JOIN genre ON track.genre_id = genre.genre_id 
    GROUP BY genre.genre_id, genre.name
    ) 
WHERE avg_unit_price > (SELECT AVG(unit_price) FROM track);