import pandas as pd
import psycopg2
from pathlib import Path
from dotenv import load_dotenv
import os

# Loading environment variables
load_dotenv()

RAW_DATA_PATH = Path("data/processed/spotify_clean.csv")

DB_PARAMS = {
    "host": os.getenv("DB_HOST"),
    "port": os.getenv("DB_PORT"),
    "database": os.getenv("DB_NAME"),
    "user": os.getenv("DB_USER"),
    "password": os.getenv("DB_PASSWORD")
}

def create_tables(cur):
    cur.execute("""
    CREATE TABLE IF NOT EXISTS artists (
        artist_id SERIAL PRIMARY KEY,
        artist_name TEXT UNIQUE
    );

    CREATE TABLE IF NOT EXISTS genres (
        genre_id SERIAL PRIMARY KEY,
        genre_name TEXT UNIQUE
    );

    CREATE TABLE IF NOT EXISTS tracks (
        track_id SERIAL PRIMARY KEY,
        track_name TEXT,
        artist_id INT REFERENCES artists(artist_id),
        genre_id INT REFERENCES genres(genre_id),
        popularity INT,
        popularity_norm FLOAT,
        danceability FLOAT,
        danceability_norm FLOAT,
        energy FLOAT,
        energy_norm FLOAT,
        valence FLOAT,
        valence_norm FLOAT,
        duration_min FLOAT,
        key_num INT,
        speechiness FLOAT,
        tempo FLOAT,
        time_signature INT,
        liveness FLOAT,
        UNIQUE(track_name, artist_id)
    );
    """)
    print("Tables created.")

def load_data():
    df = pd.read_csv(RAW_DATA_PATH)
    print(f"Loaded cleaned CSV: {df.shape}")

    conn = psycopg2.connect(**DB_PARAMS)
    cur = conn.cursor()
    create_tables(cur)

    # Genres
    genres = [(g,) for g in df['genre'].drop_duplicates().tolist()]
    cur.executemany("INSERT INTO genres (genre_name) VALUES (%s) ON CONFLICT DO NOTHING;", genres)

    # Artists
    artists = [(a,) for a in df['artist_name'].drop_duplicates().tolist()]
    cur.executemany("INSERT INTO artists (artist_name) VALUES (%s) ON CONFLICT DO NOTHING;", artists)
    conn.commit()

    # Tracks
    # dictionaries for quick id retrieval
    cur.execute("SELECT artist_id, artist_name FROM artists;")
    artist_map = {name: id for id, name in cur.fetchall()}

    cur.execute("SELECT genre_id, genre_name FROM genres;")
    genre_map = {name: id for id, name in cur.fetchall()}

    track_records = []
    for _, row in df.iterrows():
        track_records.append((
            row['track_name'],
            artist_map[row['artist_name']],
            genre_map[row['genre']],
            row['popularity'],
            row['popularity_norm'],
            row['danceability'],
            row['danceability_norm'],
            row['energy'],
            row['energy_norm'],
            row['valence'],
            row['valence_norm'],
            row['duration_min'],
            row['key_num'],
            row['speechiness'],
            row['tempo'],
            row['time_signature'],
            row['liveness']
        ))

    insert_query = """
        INSERT INTO tracks (
            track_name, artist_id, genre_id, popularity, popularity_norm,
            danceability, danceability_norm, energy, energy_norm, valence, valence_norm,
            duration_min, key_num, speechiness, tempo, time_signature, liveness
        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        ON CONFLICT (track_name, artist_id) DO NOTHING;
    """

    # executemany for quick insertion
    cur.executemany(insert_query, track_records)
    conn.commit()

    cur.close()
    conn.close()
    print("Load complete. Tracks inserted.")

if __name__ == "__main__":
    load_data()
