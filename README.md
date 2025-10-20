# Streamify Analytics

Streamify Analytics is a complete end-to-end data pipeline and analytics project built with Python, PostgreSQL, and Tableau Public.
It analyzes Spotify track data to uncover insights about artist popularity, genre trends, and track characteristics.

## Project Overview
The goal of this project is to demonstrate:
- How to build a modular ETL pipeline (Extract → Transform → Load)
- How to design and query a PostgreSQL database
- How to optimize queries using indexes
- How to create interactive dashboards in Tableau Public

## Tech Stack

| Category | Tools |
|----------|-------|
| Programming | Python 3.10+, pandas, numpy |
| Database | PostgreSQL |
| ETL | pandas, psycopg2, dotenv |
| Analytics | SQL (aggregation, CTEs, window functions) |
| Visualization | Tableau Public |
| Environment | Kaggle API, virtualenv |

##  Project Structure

```plaintext
streamify-analytics/
│
├── data/
│   ├── raw/                # Original dataset (SpotifyFeatures.csv)
│   ├── processed/          # Cleaned and normalized CSVs for analysis
│
├── etl/
│   ├── extract.py          # Download dataset from Kaggle
│   ├── transform.py        # Clean, normalize, and prepare features
│   ├── load.py             # Create PostgreSQL tables & load data
│   └── utils.py            # (optional helper functions)
│
├── sql/
│   ├── create_tables.sql       # Database schema
│   ├── analysis_queries.sql    # Key analytical queries
│   ├── optimization.sql        # Query optimization and indexing
│   └── export_for_tableau.sql  # CSV export for Tableau dashboards
│
├── notebooks/
│   └── exploratory.ipynb   # Exploratory data analysis (EDA)
│
├── dashboard/
│   ├── screenshots/        # Tableau dashboard previews
│
├── requirements.txt        # Dependencies
├── .gitignore              # Ignored files and folders
└── README.md               # Documentation
```

## ETL Pipeline

### 1. Extract

**File:** `etl/extract.py`

- Downloads the Spotify Dataset from Kaggle via API
- Loads it as a DataFrame for further processing

```bash
python etl/extract.py
```

### 2. Transform

**File:** `etl/transform.py`

- Cleans missing or duplicate records
- Converts durations to minutes
- Maps musical keys (C, C#, D...) to numeric values
- Normalizes key metrics (popularity, energy, danceability, valence)

```bash
python etl/transform.py
```

Output → `data/processed/spotify_clean.csv`

### 3. Load

**File:** `etl/load.py`

- Creates PostgreSQL tables: artists, genres, and tracks
- Inserts cleaned records into the database
- Supports .env configuration for DB credentials

```bash
python etl/load.py
```

## SQL Layer

### Analysis Queries

**File:** `sql/analysis_queries.sql`

Includes:
- Top 10 artists by popularity
- Top genres by energy
- Feel-good tracks (high valence + energy)
- Popularity deviation and tempo distribution
- Correlation of popularity with energy

### Optimization

**File:** `sql/optimization.sql`

Implements:
- Indexes for joins and filtering
- Partial and multi-column indexes
- Performance benchmarking with EXPLAIN ANALYZE

### Export for Tableau

**File:** `sql/export_for_tableau.sql`

Exports:
- artists_dashboard.csv
- genres_dashboard.csv
- tracks_dashboard.csv
  
for Tableau visualization.

## Dashboards (Tableau Public)

All dashboards were built in Tableau Public using the exported CSVs.

| Dashboard | Description | Link |
|-----------|-------------|------|
| 🎤 **Artists Dashboard** | Top 10 artists by average popularity + Energy vs Danceability scatter | [View on Tableau Public](https://public.tableau.com/views/StreamifyAnalytics/ArtistsDashboard?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link) |
| 🎧 **Genres Dashboard** | Average popularity and total tracks by genre | [View on Tableau Public](https://public.tableau.com/shared/ZQ4XKTSG8?:display_count=n&:origin=viz_share_link) |

**Screenshots are stored in:** `dashboard/screenshots/`

## Setup & Run Instructions
### 1. Clone the repository
```bash
git clone https://github.com/ksentin/streamify-analytics.git
cd streamify-analytics
```

### 2. Create a virtual environment
```bash
python -m venv venv
source venv/bin/activate   # macOS/Linux
venv\Scripts\activate      # Windows
```

### 3. Install dependencies
```bash
pip install -r requirements.txt
```

### 4. Set up environment variables
Create a .env file:
```bash
DB_HOST=localhost
DB_PORT=5432
DB_NAME=spotify_db
DB_USER=postgres
DB_PASSWORD=yourpassword
```

### 5. Run ETL pipeline
Create a .env file:
```bash
python etl/extract.py
python etl/transform.py
python etl/load.py
```

### 6. Run SQL analysis
Use psql or any SQL IDE (pgAdmin, DBeaver):
```bash
\i sql/analysis_queries.sql
```

### 7. Export for Tableau
```bash
\i sql/export_for_tableau.sql
```

Then upload CSVs to Tableau Public and build dashboards.

 ## Author

**Kseniia Tiniakova**  
Data Analyst & Engineer  
GitHub: [ksentin](https://github.com/ksentin)
