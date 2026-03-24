# Backend RSS Ingestor (MongoDB Atlas)

This folder contains a standalone Python script that ingests RSS news from:

- BBC
- CNN
- Dawn
- Business Recorder
- New York Times

It stores normalized article documents in MongoDB Atlas.

## Feed API (FastAPI)

This backend now also exposes a read-only API for the Flutter app.

Endpoint:

- `GET /articles/feed`

Query params:

- `categories`: repeatable list (`?categories=Technology&categories=Health`)
- `limit`: max articles to return (default `20`, max `100`)

Filtering rule:

1. Match preferred categories against `raw_tags` when `raw_tags` is non-empty.
2. Only when `raw_tags` is empty or missing, match against `categories`.

Sorting:

- Results are sorted by `published_at` descending.

Run the API:

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn api:app --reload --host 0.0.0.0 --port 8000
```

Health check:

```bash
curl "http://localhost:8000/health"
```

Feed example:

```bash
curl "http://localhost:8000/articles/feed?categories=Technology&categories=Health&limit=20"
```

## Behavior

- Reads the latest stored `published_at` in MongoDB.
- If records exist: ingests only articles newer than the latest stored date.
- If collection is empty: ingests only articles from the previous 5 days (configurable).
- Deduplicates records by article link and ingestion hash.

## Stored Fields

- Mandatory:
  - `title`
  - `link`
  - `summary`
  - `categories`
- Optional:
  - `image_url`
  - `body`
- Metadata:
  - `source`
  - `raw_tags`
  - `published_at`
  - `fetched_at`
  - `ingestion_id`

## Category Assignment

Hybrid strategy:

1. Map feed/source tags into app taxonomy.
2. Fallback to keyword rules using title + summary + body.
3. If nothing matches, default category is `World News`.

Taxonomy:

- Politics
- Technology
- Science
- Business
- Health
- Entertainment
- Sports
- Environment
- Education
- World News

## Setup

1. Create a virtual environment and install dependencies:

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

2. Create `.env` from `.env.example` and fill values:

```env
MONGODB_URI=...
MONGODB_DB_NAME=NewsApp
MONGODB_COLLECTION_NAME=articles
LOOKBACK_DAYS_IF_EMPTY=5
HTTP_TIMEOUT_SECONDS=15
USER_AGENT=NewsApp-RSS-Ingestor/1.0 (+https://example.local)
```

## Run

```bash
python rss_ingestor.py
```

## Notes

- Body extraction is best-effort; if unavailable, `body` is stored as empty.
- Image URL extraction is best-effort from feed metadata and page metadata.
- Feed outages are non-fatal; the script continues with other sources.
