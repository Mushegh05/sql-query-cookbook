WITH country_avg AS (
   SELECT
       billing_country,
       ROUND(AVG(total), 3) AS avg_total
   FROM invoice
   GROUP BY billing_country)
SELECT *
FROM country_avg
WHERE avg_total > (SELECT AVG(total) FROM invoice)
ORDER BY avg_total DESC;