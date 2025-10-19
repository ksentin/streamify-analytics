import os
from pathlib import Path
import pandas as pd
import subprocess

RAW_DATA_PATH = Path("data/raw/SpotifyFeatures.csv")

def download_from_kaggle():
    """Downloads a dataset from Kaggle if it doesn't already exist"""
    os.makedirs(RAW_DATA_PATH.parent, exist_ok=True)

    subprocess.run([
        "kaggle", "datasets", "download",
        "-d", "maharshipandya/spotify-dataset",
        "-p", "data/raw", "--unzip"
    ], check=True)
    print("Download complete!")

def extract_data():
    """Reads the Spotify dataset or loads it if it is missing"""
    if not RAW_DATA_PATH.exists():
        download_from_kaggle()
    else:
        print(f"Dataset found at {RAW_DATA_PATH}")

    df = pd.read_csv(RAW_DATA_PATH)
    print(f"Loaded dataset with shape: {df.shape}")
    return df

if __name__ == "__main__":
    spotify_df = extract_data()
    print(spotify_df.head())
