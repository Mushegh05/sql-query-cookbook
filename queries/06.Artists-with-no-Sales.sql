SELECT 
    artist.name 
FROM artist 
WHERE artist.artist_id NOT IN 
(SELECT 
    artist.artist_id 
FROM invoice_line 
JOIN track ON invoice_line.track_id = track.track_id
JOIN album ON track.album_id = album.album_id
JOIN artist ON artist.artist_id = album.artist_id);