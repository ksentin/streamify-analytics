import pandas as pd
import numpy as np
from pathlib import Path

RAW_DATA_PATH = Path("data/raw/SpotifyFeatures.csv")
PROCESSED_DATA_PATH = Path("data/processed/spotify_clean.csv")

def transform_data():
    # Loading data
    df = pd.read_csv(RAW_DATA_PATH)
    print(f"Loaded raw dataset: {df.shape}")

    # Basic cleaning
    df = df.dropna(subset=["artist_name", "track_name", "genre", "popularity"])
    df = df.drop_duplicates(subset=["artist_name", "track_name"])
    print(f"After cleaning: {df.shape}")

    # Feature Engineering
    df["duration_min"] = df["duration_ms"] / 60000
    df["time_signature"] = df["time_signature"].str.replace("/4", "").astype(int)

    # Converting key to numeric format
    key_map = {
        "C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5,
        "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11
    }
    df["key_num"] = df["key"].map(key_map)

    # Normalization of numeric features
    features_to_scale = ["popularity", "danceability", "energy", "valence"]
    for col in features_to_scale:
        min_val, max_val = df[col].min(), df[col].max()
        df[col + "_norm"] = (df[col] - min_val) / (max_val - min_val)

    # Selecting relevant columns
    cleaned_df = df[
        [
            "genre", "artist_name", "track_name", "popularity", "popularity_norm",
            "danceability", "danceability_norm", "energy", "energy_norm",
            "valence", "valence_norm", "duration_min", "key_num",
            "speechiness", "tempo", "time_signature", "liveness"
        ]
    ]

    # Saving the result
    PROCESSED_DATA_PATH.parent.mkdir(parents=True, exist_ok=True)
    cleaned_df.to_csv(PROCESSED_DATA_PATH, index=False)
    print(f"Cleaned data saved to {PROCESSED_DATA_PATH}")

    return cleaned_df

if __name__ == "__main__":
    df_clean = transform_data()
    print(df_clean.head())
