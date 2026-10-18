SELECT 
    media_type.name AS media_type, 
    COUNT(*) AS track_count 
FROM track 
LEFT JOIN media_type ON media_type.media_type_id = track.media_type_id 
GROUP BY media_type.media_type_id, media_type.name 
ORDER BY track_count DESC;