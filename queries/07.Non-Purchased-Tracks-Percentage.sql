WITH unpurchased_count AS (
    SELECT 
        COUNT(*) AS unpurchased 
    FROM track 
    WHERE track_id NOT IN (
    SELECT 
        track_id 
    FROM invoice_line))
SELECT 
    ROUND(
        (
            (SELECT 
                unpurchased 
            FROM unpurchased_count)
            * 100.0 / COUNT(*)
        ), 
        2) 
        AS unpurchased_percentage 
        FROM track;