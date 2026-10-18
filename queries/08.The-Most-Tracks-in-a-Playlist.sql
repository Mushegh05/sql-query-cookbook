SELECT 
    playlist.name, 
    COUNT(*) AS number_of_tracks 
FROM playlist_track 
JOIN playlist ON playlist.playlist_id = playlist_track.playlist_id 
GROUP BY playlist_track.playlist_id, playlist.name 
ORDER BY number_of_tracks DESC
LIMIT 1;