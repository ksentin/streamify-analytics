-- Exports three CSV files ready for Tableau Public

-- Artists Dashboard
COPY (
    SELECT 
        a.artist_id,
        a.artist_name,
        COUNT(t.track_id) AS total_tracks,
        ROUND(AVG(t.popularity)::numeric,2) AS avg_popularity,
        ROUND(AVG(t.energy)::numeric,2) AS avg_energy,
        ROUND(AVG(t.danceability)::numeric,2) AS avg_danceability
    FROM artists a
    LEFT JOIN tracks t ON a.artist_id = t.artist_id
    GROUP BY a.artist_id, a.artist_name
) TO :path WITH CSV HEADER;

-- Genres Dashboard
COPY (
    SELECT 
        g.genre_id,
        g.genre_name,
        COUNT(t.track_id) AS total_tracks,
        ROUND(AVG(t.popularity)::numeric,2) AS avg_popularity,
        ROUND(AVG(t.energy)::numeric,2) AS avg_energy,
        ROUND(AVG(t.danceability)::numeric,2) AS avg_danceability
    FROM genres g
    LEFT JOIN tracks t ON g.genre_id = t.genre_id
    GROUP BY g.genre_id, g.genre_name
) TO :path WITH CSV HEADER;

-- Tracks Dashboard
COPY (
    SELECT 
        t.track_id,
        t.track_name,
        a.artist_name,
        g.genre_name,
        t.popularity,
        t.popularity_norm,
        t.energy,
        t.valence,
        t.danceability,
        CASE 
            WHEN t.valence > 0.8 AND t.energy > 0.7 THEN 'Feel-good'
            ELSE 'Regular'
        END AS mood,
        CASE
            WHEN t.tempo < 90 THEN 'Slow'
            WHEN t.tempo BETWEEN 90 AND 120 THEN 'Medium'
            ELSE 'Fast'
        END AS tempo_category,
        ABS(t.popularity_norm - (SELECT AVG(popularity_norm) FROM tracks)) AS pop_deviation
    FROM tracks t
    JOIN artists a ON t.artist_id = a.artist_id
    JOIN genres g ON t.genre_id = g.genre_id
) TO :path WITH CSV HEADER;