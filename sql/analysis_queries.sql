-- Top 10 artists by average popularity 
select a.artist_name, round(avg(t.popularity), 2) as avg_popularity, count(*) as track_count
from tracks t
join artists a on a.artist_id = t.artist_id
group by a.artist_name
having count(*) > 10
order by avg_popularity desc
limit 10;

-- Top genres by average popularity
select g.genre_name, round(avg(t.popularity), 2) as avg_popularity
from tracks t
join genres g on g.genre_id = t.genre_id
group by g.genre_name
order by avg_popularity desc
limit 5;

-- Top 10 artists by number of hits and average energy
with artist_stats as (
    select t.artist_id,
           count(*) as track_count,
           round(avg(t.energy)::numeric, 2) as avg_energy
    from tracks t
	where t.popularity_norm > 0.9
    group by t.artist_id
)
select a.artist_name, s.track_count, s.avg_energy
from artist_stats s
join artists a on a.artist_id = s.artist_id
order by s.track_count desc, s.avg_energy desc
limit 10;

-- Deviation of track popularity from the average
select t.track_name, a.artist_name, g.genre_name, t.popularity,
       case 
           when t.popularity > (select avg(popularity) from tracks) then 'Above Avg'
           else 'Below Avg'
       end as popularity_level
from tracks t
join artists a on t.artist_id = a.artist_id
join genres g on t.genre_id = g.genre_id
order by t.popularity desc
limit 20;

-- Track rating within the genre
select t.track_name, a.artist_name, g.genre_name, t.popularity,
		rank() over (partition by g.genre_name order by t.popularity desc) as genre_rank
from tracks t
join artists a on t.artist_id = a.artist_id
join genres g on t.genre_id = g.genre_id
where t.popularity > 50
order by genre_rank, g.genre_name;

-- “Feel-good” tracks
select t.track_name, a.artist_name, g.genre_name, t.valence, t.energy,
		case 
			when t.valence > 0.8 and t.energy > 0.7 then 'Feel-good'
			else 'Regular'
		end as mood
from tracks t
join artists a on t.artist_id = a.artist_id
join genres g on t.genre_id = g.genre_id
order by t.valence desc, t.energy desc
limit 10;

-- Deviation of popularity from the average
with avg_pop as (
	select avg(popularity_norm) as mean_pop 
	from tracks
)
select track_name, abs(popularity_norm - mean_pop) as deviation
from tracks, avg_pop
order by deviation desc
limit 10;

-- Distribution of tracks by tempo
select
    case 
        when tempo < 90 then 'Slow'
        when tempo between 90 and 120 then 'Medium'
        else 'Fast'
    end as tempo_category,
    count(*) as track_count
from tracks
group by tempo_category
order by track_count desc;

-- Correlation of popularity with energy
select corr(popularity_norm, energy_norm) as corr_pop_energy
from tracks;

-- Top artists by "danceability"
with dance_stats as (
    select a.artist_name, avg(t.danceability) as avg_dance
    from tracks t
    join artists a on t.artist_id = a.artist_id
    group by a.artist_name
)
select artist_name, avg_dance,
       rank() over (order by avg_dance desc) as dance_rank
from dance_stats
limit 5;
