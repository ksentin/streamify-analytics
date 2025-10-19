-- Check basic query performance
EXPLAIN ANALYZE
select a.artist_name, avg(t.popularity)
from tracks t
join artists a on a.artist_id = t.artist_id
group by a.artist_name;

-- Index for fast JOIN with artists
CREATE INDEX IF NOT EXISTS idx_tracks_artist_id ON tracks(artist_id);

-- Index for fast JOIN with genres
CREATE INDEX IF NOT EXISTS idx_tracks_genre_id ON tracks(genre_id);

-- Index for filtering popular tracks
CREATE INDEX IF NOT EXISTS idx_tracks_popularity_norm ON tracks(popularity_norm);

-- Index for text search by tracks
CREATE INDEX IF NOT EXISTS idx_track_name_gin ON tracks USING gin (to_tsvector('english', track_name));

-- Checking performance after index creation
EXPLAIN ANALYZE
select a.artist_name, avg(t.popularity)
from tracks t
join artists a on a.artist_id = t.artist_id
group by a.artist_name;

-- Popular query optimization with filtering
EXPLAIN ANALYZE
select a.artist_name, round(avg(t.energy), 2) as avg_energy
from tracks t
join artists a on a.artist_id = t.artist_id
where t.popularity_norm > 0.8
group by a.artist_name
order by avg_energy desc
limit 10;

-- Partial Index
CREATE INDEX IF NOT EXISTS idx_high_pop_tracks 
ON tracks(popularity_norm)
WHERE popularity_norm > 0.8;

-- Multi-column Index
CREATE INDEX IF NOT EXISTS idx_genre_popularity 
ON tracks(genre_id, popularity);

EXPLAIN (ANALYZE, BUFFERS)
select g.genre_name, avg(t.popularity)
from tracks t
join genres g on g.genre_id = t.genre_id
where t.popularity > 80
group by g.genre_name
order by avg(t.popularity) desc;

-- Clean (optional)

-- DROP INDEX idx_tracks_artist_id;
-- DROP INDEX idx_tracks_genre_id;
-- DROP INDEX idx_tracks_popularity_norm;
-- DROP INDEX idx_track_name_gin;
-- DROP INDEX idx_high_pop_tracks;
-- DROP INDEX idx_genre_popularity;
