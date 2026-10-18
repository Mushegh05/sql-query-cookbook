# SQL Query Cookbook: Chinook Database

A portfolio of 20 practical business queries and insights built on the Chinook PostgreSQL database.

## Dataset Overview
The Chinook database represents a digital media store, including tables for artists, albums, media tracks, invoices, and customers.


## Skills demonstrated
JOINs (INNER, LEFT, self-join) · aggregation with GROUP BY / HAVING · subqueries and CTEs · EXISTS / NOT EXISTS · COALESCE · data-quality checks

## Table of contents
1. [Top 10 Revenue-Generating Tracks](#1-top-10-revenue-generating-tracks)
2. [Top Revenue-Generating Genres](#2-top-revenue-generating-genres)
3. [Top Revenue-Generating Countries](#3-top-revenue-generating-countries)
4. [Top 5 customers by lifetime spend](#4-top-5-customers-by-lifetime-spend)
5. [Employees' Customer Count and Managers](#5-employees-customer-count-and-managers)
6. [Artists Who Never Sold a Track](#6-artists-who-never-sold-a-track)
7. [Non-Purchased Tracks Percentage](#7-non-purchased-tracks-percentage)
8. [The Most Tracks in a Playlist](#8-the-most-tracks-in-a-playlist)
9. [Small Market Countries](#9-small-market-countries)
10. [High-Cost Tracks](#10-high-cost-tracks)
11. [Artist Albums Count and Revenue](#11-artist-albums-count-and-revenue)
12. [Missing Composer tracks](#12-missing-composer-tracks)
13. [Longest and Shortest tracks in each genre](#13-longest-and-shortest-tracks-in-each-genre)
14. [High-Value Customer Report](#14-high-value-customer-report)
15. [Most Revenue per Employee](#15-most-revenue-per-employee-from-his-assigned-customers)
16. [Common Media Types](#16-common-media-types)
17. [Countries with Above-Average Income](#17-countries-with-above-average-income)
18. [Customers without $10+ invoices](#18-finding-customers-without-10-invoices)
19. [Average Tracks Per Album and Genre](#19-average-number-of-tracks-per-album-and-genre)
20. [Higher than Average Price Genres](#20-higher-than-average-price-genres)

## Setup
Tested on PostgreSQL 18. The queries use the lowercase `snake_case` names of the PostgreSQL build of Chinook (`invoice_line`, `unit_price`). Other Chinook builds name things differently, so they may not run unchanged.

1. Download `Chinook_PostgreSql.sql` from the [Chinook releases page](https://github.com/lerocha/chinook-database/releases).
2. Connect to the default `postgres` database (not `chinook`, because the script drops and recreates it). Set the client encoding first so accented names load correctly.

   Windows (Command Prompt):
```
   set PGCLIENTENCODING=UTF8
   psql -U postgres
```
   macOS / Linux:
```
   PGCLIENTENCODING=UTF8 psql -U postgres
```
3. Load the file:
```
   \i 'path/to/Chinook_PostgreSql.sql'
```
4. Check it worked:
```
   \c chinook
   \dt
   SELECT COUNT(*) FROM track;
```
   You should see 11 tables and a count of 3503.

Run any query from the `queries/` folder with `psql -U postgres -d chinook -f queries/<file>.sql`.

## Acknowledgements
Dataset: [Chinook Database](https://github.com/lerocha/chinook-database) by [lerocha](https://github.com/lerocha), a sample database for a digital media store.

---

## Queries & Business Insights

### 1. Top 10 Revenue-Generating Tracks
**Question:** Which 10 tracks generate the most revenue, and how much has each earned?

```sql
SELECT 
    track.track_id,
    track.name,
    SUM(invoice_line.quantity * invoice_line.unit_price) AS revenue
FROM invoice_line
JOIN track ON track.track_id = invoice_line.track_id
GROUP BY track.track_id, track.name
ORDER BY revenue DESC
LIMIT 10;
```
| track_id | name | revenue ($) |
|---|---|---|
| 3177 | Hot Girl | 3.98 |
| 3250 | Pilot | 3.98 |
| 3223 | How to Stop an Exploding Man | 3.98 |
| 3200 | Gay Witch Hunt | 3.98 |
| 2832 | The Woman King | 3.98 |
| 2850 | The Fix | 3.98 |
| 3214 | Phyllis's Wedding | 3.98 |
| 2868 | Walkabout | 3.98 |
| 2900 | Exposé | 1.99 |
| 2864 | Orientation | 1.99 |

Business insight: The top 8 tracks made $3.98 revenue, and the other 2 made $1.99 revenue.

### 2. Top Revenue-Generating Genres
**Question:** Which genres bring in the most total revenue, and what's the average track price per genre?

```sql
 SELECT 
    genre.name AS genre_name, 
    SUM(invoice_line.unit_price * invoice_line.quantity) AS total_revenue, 
    ROUND(AVG(invoice_line.unit_price), 2) AS average_track_price 
FROM track 
JOIN genre ON genre.genre_id = track.genre_id 
JOIN invoice_line ON track.track_id = invoice_line.track_id 
GROUP BY genre.genre_id, genre.name 
ORDER BY total_revenue DESC;
 ```

|genre_name     | total_revenue | average_track_price|
|---|---|---|
 |Rock               |        826.65 |                0.99|
 |Latin              |        382.14 |                0.99|
 |Metal              |        261.36 |                0.99|
 |Alternative & Punk |        241.56 |                0.99|
 |TV Shows           |         93.53 |                1.99|
 |Jazz               |         79.20 |                0.99|
 |Blues              |         60.39 |                0.99|
 |Drama              |         57.71 |                1.99|
 |R&B/Soul           |         40.59 |                0.99|
 |Classical          |         40.59 |                0.99|
 |Sci Fi & Fantasy   |         39.80 |                1.99|
 |Reggae             |         29.70 |                0.99|
 |Pop                |         27.72 |                0.99|
 |Soundtrack         |         19.80 |                0.99|
 |Comedy             |         17.91 |                1.99|
 |Hip Hop/Rap        |         16.83 |                0.99|
 |Bossa Nova         |         14.85 |                0.99|
 |Alternative        |         13.86 |                0.99|
 |World              |         12.87 |                0.99|
 |Science Fiction    |         11.94 |                1.99|
 |Heavy Metal        |         11.88 |                0.99|
 |Electronica/Dance  |         11.88 |                0.99|
 |Easy Listening     |          9.90 |                0.99|
 |Rock And Roll      |          5.94 |                0.99|

 Business insight: The most amount of revenue comes from Rock genre tracks, because it has the widest catalog.

### 3. Top Revenue-Generating Countries

**Question:** Which countries generate the most revenue, and how does average order size compare between them?

```sql
 SELECT 
    billing_country AS country, 
    SUM(total) AS revenue, 
    ROUND(AVG(total), 2) AS average_order_size 
FROM invoice 
GROUP BY country 
ORDER BY revenue DESC;
 ```

|country| revenue | average_order_size|
|---|---|---|
| USA | 523.06 | 5.75|
| Canada | 303.96 | 5.43|
| France | 195.10 | 5.57|
| Brazil | 190.10 | 5.43|
| Germany | 156.48 | 5.59|
| United Kingdom | 112.86 | 5.37|
| Czech Republic | 90.24 | 6.45|
| Portugal | 77.24 | 5.52|
| India | 75.26 | 5.79|
| Chile | 46.62 | 6.66|
| Ireland | 45.62 | 6.52|
| Hungary | 45.62 | 6.52|
| Austria | 42.62 | 6.09|
| Finland | 41.62 | 5.95|
| Netherlands | 40.62 | 5.80|
| Norway | 39.62 | 5.66|
| Sweden | 38.62 | 5.52|
| Argentina | 37.62 | 5.37|
| Belgium | 37.62 | 5.37|
| Poland | 37.62 | 5.37|
| Australia | 37.62 | 5.37|
| Italy | 37.62 | 5.37|
| Denmark | 37.62 | 5.37|
| Spain | 37.62 | 5.37|

Business insight: The most amount of revenue comes from USA. The average order sizes from all countries are close - from $5.37 to $6.66.

### 4. Top 5 customers by lifetime spend
**Question:** Who are the top 5 customers by lifetime spend, and which support rep manages each?

```sql
SELECT 
    (customer.first_name || ' ' || customer.last_name) AS customer_name,
    SUM(invoice.total) AS total_spent,
    (employee.first_name || ' ' || employee.last_name) AS support_rep_name 
FROM invoice 
JOIN customer ON invoice.customer_id = customer.customer_id 
JOIN employee ON employee.employee_id = customer.support_rep_id 
GROUP BY 
    customer.customer_id,
    customer.first_name,
    customer.last_name,
    employee.first_name,
    employee.last_name
ORDER BY total_spent DESC
LIMIT 5;
```
|customer_name | total_spent | support_rep_name |
|---|---|---|
 | Helena Holý | 49.62 | Steve Johnson |
 | Richard Cunningham | 47.62 | Margaret Park |
 | Luis Rojas | 46.62 | Steve Johnson |
 | Ladislav Kovács | 45.62 | Jane Peacock |
 | Hugh O'Reilly | 45.62 | Jane Peacock |

 Business insight: None of the customers have spent more than $50, and 2 of the Top 3 are Steve Johnson's customers.

 ### 5. Employees' Customer Count and Managers.

 **Question:** How many customers does each employee support, and who's their manager?

 ```sql
 SELECT 
    (e1.first_name || ' ' || e1.last_name) AS employee_name,
    COUNT(customer.customer_id) AS customer_count,
    (e2.first_name || ' ' || e2.last_name) AS manager
FROM customer 
JOIN employee e1 ON customer.support_rep_id = e1.employee_id 
JOIN employee e2 ON e1.reports_to = e2.employee_id 
GROUP BY 
    e1.employee_id,
    e1.first_name,
    e1.last_name,
    e2.first_name,
    e2.last_name
ORDER BY customer_count DESC;
 ```
 | employee_name | customer_count | manager |
|---|---|---|
| Jane Peacock  | 21 | Nancy Edwards |
| Margaret Park | 20 | Nancy Edwards |
| Steve Johnson | 18 | Nancy Edwards |

Business insight: All employees have almost equal amount of customers (about 20) and their manager is the same.

### 6. Artists Who Never Sold a Track.

**Question:** Which artists have never sold a single track?

```sql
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
```
| name |
|---|
| Milton Nascimento & Bebeto |
| Azymuth |
| João Gilberto |
| Bebel Gilberto |
| Jorge Vercilo |
| Baby Consuelo |
| Ney Matogrosso |
| Luiz Melodia |
| Nando Reis |
| Pedro Luís & A Parede |
| ... |

[Full output: 110 rows (CSV)](results/06.Artists-with-No-Sales.csv)

Business insight: There are 110 artists out of 275, who didn't sell any tracks.

### 7. Non-Purchased Tracks Percentage

**Question:** What percentage of the entire track catalog has never been purchased at all?

```sql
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
```

| unpurchased_percentage |
|---|
| 43.36 |

Business insight: About 43% of the tracks are not sold at all, Which means that about 57% of the tracks were sold, meaning more than half of the tracks were actually sold.

### 8. The Most Tracks in a Playlist
**Question:** Which playlists contain the most tracks?

```sql
SELECT 
    playlist_track.playlist_id,
    playlist.name, 
    COUNT(*) AS number_of_tracks 
FROM playlist_track 
JOIN playlist ON playlist.playlist_id = playlist_track.playlist_id 
GROUP BY playlist_track.playlist_id, playlist.name 
ORDER BY number_of_tracks DESC
LIMIT 5;
```
| playlist_id | name | number_of_tracks |
|---|---|---|
| 8 | Music | 3290 |
| 1 | Music | 3290 |
| 5 | 90’s Music | 1477 |
| 10 | TV Shows | 213 |
| 3 | TV Shows | 213 |

Business insight: The 2 playlists named "Music" contain 3290 tracks each which is a huge number of tracks. Only 213 tracks from the entire database are not included in these playlists.

### 9. Small Market Countries.
**Question:** Which countries have fewer than 3 customers (small/niche markets)?

```sql
SELECT 
    country, 
    COUNT(*) AS number_of_customers 
FROM customer 
GROUP BY country 
HAVING COUNT(*) < 3 
ORDER BY number_of_customers DESC;
```
| country | number_of_customers |
|---|---|
| India | 2 |
| Czech Republic | 2 |
| Portugal | 2 |
| Hungary | 1 |
| Belgium | 1 |
| Chile | 1 |
| Sweden | 1 |
| Argentina | 1 |
| Netherlands | 1 |
| Austria | 1 |
| Australia | 1 |
| Poland | 1 |
| Ireland | 1 |
| Denmark | 1 |
| Finland | 1 |
| Norway | 1 |
| Spain | 1 |
| Italy | 1 |

Business insight: 18 out of 24 countries have fewer than 3 customers.

### 10. High-Cost Tracks.
**Question:** Which tracks are priced above the catalog average - and are they concentrated in specific genres?

```sql
SELECT 
    genre.name AS genre_name, 
    COUNT(*) AS high_cost_tracks_count 
FROM track 
JOIN genre ON track.genre_id = genre.genre_id 
WHERE track.unit_price > (SELECT AVG(unit_price) FROM track)
GROUP BY genre.genre_id, genre.name
ORDER BY high_cost_tracks_count DESC;
```
| genre_name | high_cost_tracks_count|
|---|---|
| TV Shows | 93 |
| Drama | 64 |
| Sci Fi & Fantasy | 26 |
| Comedy | 17 |
| Science Fiction | 13 |

Business insight: TV Show, Drama, Sci Fi, Comedy, Science Fiction tracks are all $1.99 contents.

### 11. Artist Albums Count and Revenue.
**Question:** For each artist, how many albums do they have and how much total revenue have they generated?

```sql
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
```
| artist_name | total_albums | revenue |
|---|---|---|
| Iron Maiden | 21 | 138.60 |
| U2 | 10 | 105.93 |
| Metallica | 10 | 90.09 |
| Led Zeppelin | 14 | 86.13 |
| Lost | 4 | 81.59 |
| The Office | 3 | 49.75 |
| Os Paralamas Do Sucesso | 3 | 44.55 |
| Deep Purple | 11 | 43.56 |
| Faith No More | 4 | 41.58 |
| Eric Clapton | 2 | 39.60 |
| R.E.M. | 3 | 38.61 |
| Creedence Clearwater Revival | 2 | 36.63 |
| Queen | 3 | 36.63 |
| Battlestar Galactica (Classic) | 1 | 35.82 |
| Guns N' Roses | 3 | 35.64 |
| Titãs | 2 | 33.66 |
| Green Day | 2 | 32.67 |
| Pearl Jam | 5 | 31.68 |
| Kiss | 2 | 30.69 |
| Van Halen | 4 | 28.71 |
| ... | | |

[Full output: 275 rows (CSV)](results/11.Artist-Albums-Count-and-Revenue.csv)

Business insight: The most amount of revenue is generated by the artist Iron Maiden - $138

### 12. Missing Composer tracks.
**Question:** Which tracks are missing composer information (a data-quality report)?

```sql
SELECT 
    name AS track_name 
FROM track 
WHERE composer IS NULL;
```
| track_name |
|---|
| Desafinado |
| Garota De Ipanema |
| Samba De Uma Nota Só (One Note Samba) |
| Por Causa De Você |
| Ligia |
| Fotografia |
| Dindi (Dindi) |
| Se Todos Fossem Iguais A Você (Instrumental) |
| Falando De Amor |
| Angela |
| ... |

[Full output: 977 rows (CSV)](results/12.Missing-Composer-Tracks.csv)

Business insight: There are 977 tracks out of roughly 3500 with no composers mentioned, which is a pretty big percentage of tracks. That means that this is not high quality data, and using the composers column can lead to misleading conclusions.

### 13. Longest and Shortest tracks in each genre
**Question:** What's the longest and shortest track in each genre?

```sql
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
```
| track_name | genre_name | milliseconds |
|---|---|---|
| É Uma Partida De Futebol | Rock | 1071 |
| Dazed And Confused | Rock | 1612329 |
| Outra Vez | Jazz | 126511 |
| My Funny Valentine (Live) | Jazz | 907520 |
| The Hellion | Metal | 41900 |
| Rime of the Ancient Mariner | Metal | 816509 |
| Now Sports | Alternative & Punk | 4884 |
| Homecoming / The Death Of St. Jimmy / East 12th St. / Nobody Likes You / Rock And Roll Girlfriend / We're Coming Home  | Alternative & Punk | 558602 |
| Good Golly Miss Molly | Rock And Roll | 106266 |
| Slow Down | Rock And Roll | 163265 |
| Too Many Ways (Alternate) | Blues | 135053 |
| Talkin' 'Bout Women Obviously | Blues | 589531 |
| Mateus Enter | Latin | 33149 |
| Faroeste Caboclo | Latin | 543007 |
| Pensamento | Reggae | 173008 |
| Equal Rights Downpresser Man | Reggae | 366733 |
| I Heard Love Is Blind | Pop | 129666 |
| Amy Amy Amy (Outro) | Pop | 663426 |
| Casinha Feliz | Soundtrack | 32287 |
| Always Forever Now | Soundtrack | 383764 |
| Formosa | Bossa Nova | 137482 |
| Samba Da Bênção | Bossa Nova | 409965 |
| Love And Marriage | Easy Listening | 89730 |
| Mack The Knife | Easy Listening | 292075 |
| Intro- Churchill S Speech | Heavy Metal | 48013 |
| Dance Of Death | Heavy Metal | 516649 |
| Papa's Got A Brand New Bag Pt.1 | R&B/Soul | 127399 |
| Rehab (Hot Chip Remix) | R&B/Soul | 418293 |
| Chapa o Coco | Electronica/Dance | 143830 |
| Just Another Story | Electronica/Dance | 529684 |
| Demorou! | World | 39131 |
| I Ka Barra (Your Work) | World | 300605 |
| Commercial 1 | Hip Hop/Rap | 7941 |
| Se Liga | Hip Hop/Rap | 410409 |
| A Measure of Salvation | Science Fiction | 2563938 |
| Hero | Science Fiction | 2713755 |
| Michael's Birthday | TV Shows | 1237791 |
| Occupation / Precipice | TV Shows | 5286953 |
| Crossroads, Pt. 1 | Sci Fi & Fantasy | 2622622 |
| Greetings from Earth, Pt. 1 | Sci Fi & Fantasy | 2960293 |
| LOST Season 4 Trailer | Drama | 112712 |
| Through a Looking Glass | Drama | 5088838 |
| Product Recall | Comedy | 1268268 |
| The Job | Comedy | 2541875 |
| She'll Never Be Your Man | Alternative | 204078 |
| Reach Down | Alternative | 672773 |
| Étude 1, In C Major - Preludio (Presto) - Liszt | Classical | 51780 |
| Adagio for Strings from the String Quartet, Op. 11 | Classical | 596519 |
| Die Zauberflöte, K.620: "Der Hölle Rache Kocht in Meinem Herze" | Opera | 174813 |

Business insight: Some tracks are only a few seconds long, and some are longer than an hour.

### 14. High-Value Customer Report
**Question:** Which customers have spent more than the average customer total?

```sql
WITH customer_total AS (
    SELECT 
        invoice.customer_id, 
        (customer.first_name || ' ' || customer.last_name) AS customer_name, 
        SUM(invoice.total) AS total 
    FROM invoice 
    JOIN customer ON customer.customer_id = invoice.customer_id 
    GROUP BY invoice.customer_id, customer_name)
SELECT * 
FROM customer_total 
WHERE total > (SELECT AVG(total) FROM customer_total) 
ORDER BY total DESC;
```
| customer_id | customer_name | total |
|---|---|---|
| 6 | Helena Holý | 49.62 |
| 26 | Richard Cunningham | 47.62 |
| 57 | Luis Rojas | 46.62 |
| 45 | Ladislav Kovács | 45.62 |
| 46 | Hugh O'Reilly | 45.62 |
| 24 | Frank Ralston | 43.62 |
| 28 | Julia Barnett | 43.62 |
| 37 | Fynn Zimmermann | 43.62 |
| 7 | Astrid Gruber | 42.62 |
| 25 | Victor Stevens | 42.62 |
| 44 | Terhi Hämäläinen | 41.62 |
| 43 | Isabelle Mercier | 40.62 |
| 48 | Johannes Van der Berg | 40.62 |
| 5 | František Wichterlová | 40.62 |
| 34 | João Fernandes | 39.62 |
| 17 | Jack Smith | 39.62 |
| 22 | Heather Leacock | 39.62 |
| 20 | Dan Miller | 39.62 |
| 42 | Wyatt Girard | 39.62 |
| 1 | Luís Gonçalves | 39.62 |
| 4 | Bjørn Hansen | 39.62 |
| 3 | François Tremblay | 39.62 |

Business insight: On average these customers spent around $40-50, so the amount spent doesn't vary too much.

### 15. Most Revenue per Employee From Assigned Customers.

**Question:** Which employees' assigned customers have generated the most combined revenue?

```sql
SELECT 
    (employee.first_name || ' ' || employee.last_name) AS employee_name, 
    SUM(invoice.total) AS revenue 
FROM invoice 
LEFT JOIN customer ON customer.customer_id = invoice.customer_id 
LEFT JOIN employee ON employee.employee_id = customer.support_rep_id 
GROUP BY customer.support_rep_id, employee.first_name, employee.last_name 
ORDER BY revenue DESC;
```
| employee_name | revenue |
|---|---|
| Jane Peacock  |  833.04 |
| Margaret Park |  775.40 |
| Steve Johnson |  720.16 |

Business insight: These 3 are the only employees assigned to the customers, but their revenues don't vary too much - $720-830.

### 16. Common Media Types

**Question:** Which media types are most and least common across the catalog?

```sql
SELECT 
    media_type.name AS media_type, 
    COUNT(*) AS track_count 
FROM track 
LEFT JOIN media_type ON media_type.media_type_id = track.media_type_id 
GROUP BY media_type.media_type_id, media_type.name 
ORDER BY track_count DESC;
```
| media_type | track_count |
|---|---|
| MPEG audio file | 3034 |
| Protected AAC audio file | 237 |
| Protected MPEG-4 video file | 214 |
| AAC audio file | 11 |
| Purchased AAC audio file | 7 |

Business insight: MPEG audio file media type is the most common among all tracks - 3034 out of roughly 3500 tracks! The least common type is Purchased AAC audio file media type.

### 17. Countries with Above-Average Order Size.
**Question:** Which countries' average invoice total exceeds the global average invoice total?

```sql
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
```

| billing_country | avg_total |
|---|---|
| Chile | 6.660 |
| Hungary | 6.517 |
| Ireland | 6.517 |
| Czech Republic | 6.446 |
| Austria | 6.089 |
| Finland | 5.946 |
| Netherlands | 5.803 |
| India | 5.789 |
| USA | 5.748 |
| Norway | 5.660 |

Business insight: Chile, Hungary, Ireland and Czech Republic place the largest average orders ($6.45 to $6.66) against a global average of about $5.65.

### 18. Finding Customers without $10+ invoices.

**Question:** Which customers have never placed a single invoice over $10?

```sql
SELECT 
    (customer.first_name || ' ' || customer.last_name) AS customer_name 
FROM customer 
WHERE NOT EXISTS (SELECT 1 FROM invoice WHERE invoice.customer_id = customer.customer_id AND invoice.total > 10);
```
| customer_name |
|---|
| |

(0 rows)

Business insight: All customers have placed at least 1 invoice over $10.

### 19. Average Number of Tracks Per Album and Genre.
**Question:** What's the average number of tracks per album, broken down by genre?

```sql
SELECT 
    genre.name AS genre, 
    ROUND(COUNT(track.track_id)::numeric / COUNT(DISTINCT track.album_id), 2) AS avg_tracks_per_album,
    COUNT(DISTINCT track.album_id) AS albums
FROM track 
LEFT JOIN genre ON track.genre_id = genre.genre_id 
GROUP BY genre.genre_id, genre.name 
ORDER BY avg_tracks_per_album;
```
| genre | avg_tracks_per_album | albums |
|---|---|---|
| Opera | 1.00 | 1 |
| Classical | 1.03 | 72 |
| Science Fiction | 6.50 | 2 |
| Alternative | 8.00 | 5 |
| TV Shows | 9.30 | 10 |
| Heavy Metal | 9.33 | 3 |
| World | 9.33 | 3 |
| Jazz | 10.00 | 13 |
| Electronica/Dance | 10.00 | 3 |
| Metal | 10.69 | 35 |
| Soundtrack | 10.75 | 4 |
| Rock | 11.09 | 117 |
| Blues | 11.57 | 7 |
| Rock And Roll | 12.00 | 1 |
| Sci Fi & Fantasy | 13.00 | 2 |
| Alternative & Punk | 14.43 | 23 |
| Reggae | 14.50 | 4 |
| Latin | 14.85 | 39 |
| Bossa Nova | 15.00 | 1 |
| R&B/Soul | 15.25 | 4 |
| Drama | 16.00 | 4 |
| Pop | 16.00 | 3 |
| Comedy | 17.00 | 1 |
| Hip Hop/Rap | 17.50 | 2 |
| Easy Listening | 24.00 | 1 |

Business insight: The sum of the albums number is 360, but there are only 347 albums, meaning most albums contain tracks from only 1 genre.

### 20. Higher than Average Price Genres.

**Question:** Which genres have an average track price above the overall catalog average?

```sql
SELECT * 
FROM (
    SELECT 
        genre.name AS genre, 
        ROUND(AVG(unit_price), 2) AS avg_unit_price 
    FROM track 
    LEFT JOIN genre ON track.genre_id = genre.genre_id 
    GROUP BY genre.genre_id, genre.name
    ) AS genre_prices
WHERE avg_unit_price > (SELECT AVG(unit_price) FROM track);
```
| genre | avg_unit_price |
|---|---|
| Comedy | 1.99 |
| TV Shows | 1.99 |
| Sci Fi & Fantasy | 1.99 |
| Science Fiction | 1.99 |
| Drama | 1.99 |

Business insight: Genres have an average track price of $0.99 or $1.99, and only those genres with $1.99 average track price are above the overall catalog average.