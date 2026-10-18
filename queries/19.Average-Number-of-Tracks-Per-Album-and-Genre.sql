SELECT 
    genre.name AS genre, 
    ROUND(COUNT(track.track_id)::numeric / COUNT(DISTINCT track.album_id), 2) AS avg_tracks_per_album 
FROM track 
LEFT JOIN genre ON track.genre_id = genre.genre_id 
GROUP BY genre.genre_id, genre.name 
ORDER BY avg_tracks_per_album;