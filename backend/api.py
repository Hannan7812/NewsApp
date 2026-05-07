from fastapi import FastAPI, Query
from fastapi.middleware.cors import CORSMiddleware
from pymongo.collection import Collection
from pymongo.errors import ConnectionFailure
from typing import Any, Dict, List
import logging
import os
from datetime import datetime

from rss_ingestor import get_collection, load_config

# ------------------ Logging Setup ------------------
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("newsapp")

app = FastAPI(title="NewsApp Feed API", version="1.0.0")

# Keep CORS open for local dev across emulator/web targets.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ------------------ Startup DB Check ------------------
@app.on_event("startup")
def startup_db_check():
    try:
        collection = _get_articles_collection()
        # Force actual DB connection
        collection.database.client.admin.command("ping")
        logger.info("✅ Database connection established successfully.")
    except ConnectionFailure as e:
        logger.error(f"❌ Database connection failed: {e}")
    except Exception as e:
        logger.error(f"⚠️ Unexpected error during DB connection: {e}")


# ------------------ Helpers ------------------
def _normalize_values(values: List[str]) -> List[str]:
    normalized: List[str] = []
    seen = set()
    for value in values:
        cleaned = value.strip().lower()
        if cleaned and cleaned not in seen:
            normalized.append(cleaned)
            seen.add(cleaned)
    return normalized


def _serialize_article(doc: Dict[str, Any]) -> Dict[str, Any]:
    def to_iso(value: Any) -> str | None:
        if isinstance(value, datetime):
            return value.isoformat().replace("+00:00", "Z")
        return None

    return {
        "_id": str(doc.get("_id", "")) or None,
        "ingestion_id": doc.get("ingestion_id"),
        "source": doc.get("source"),
        "title": doc.get("title"),
        "link": doc.get("link"),
        "image_url": doc.get("image_url"),
        "summary": doc.get("summary"),
        "body": doc.get("body"),
        "categories": doc.get("categories") if isinstance(doc.get("categories"), list) else [],
        "raw_tags": doc.get("raw_tags") if isinstance(doc.get("raw_tags"), list) else [],
        "published_at": to_iso(doc.get("published_at")),
        "fetched_at": to_iso(doc.get("fetched_at")),
        "political-lean": doc.get("political-lean") if isinstance(doc.get("political-lean"), str) else "neutral",
        "sentiment": doc.get("sentiment") if isinstance(doc.get("sentiment"), str) else "neutral",
        "Key-entities": doc.get("Key-entities") if isinstance(doc.get("Key-entities"), list) else [],
        "PositiveKeywords": doc.get("PositiveKeywords") if isinstance(doc.get("PositiveKeywords"), list) else [],
        "NegativeKeywords": doc.get("NegativeKeywords") if isinstance(doc.get("NegativeKeywords"), list) else [],
        "LeftistKeywords": doc.get("LeftistKeywords") if isinstance(doc.get("LeftistKeywords"), list) else [],
        "RightistKeywords": doc.get("RightistKeywords") if isinstance(doc.get("RightistKeywords"), list) else [],
        "SentimentScore": doc.get("SentimentScore") if isinstance(doc.get("SentimentScore"), dict) else {
            "optimistic": 33.33,
            "pessimistic": 33.33,
            "neutral": 33.34,
        },
        "PoliticalLeanScore": doc.get("PoliticalLeanScore") if isinstance(doc.get("PoliticalLeanScore"), dict) else {
            "leftist": 33.33,
            "rightist": 33.33,
            "neutral": 33.34,
        },
    }


def _build_feed_pipeline(preferred_categories: List[str], limit: int, offset: int) -> List[Dict[str, Any]]:
    pipeline: List[Dict[str, Any]] = [
        {
            "$addFields": {
                "_raw_tags_safe": {"$ifNull": ["$raw_tags", []]},
                "_categories_safe": {"$ifNull": ["$categories", []]},
            }
        },
        {
            "$addFields": {
                "_raw_tags_lower": {
                    "$map": {
                        "input": "$_raw_tags_safe",
                        "as": "item",
                        "in": {
                            "$toLower": {
                                "$trim": {
                                    "input": {
                                        "$toString": "$$item",
                                    }
                                }
                            }
                        },
                    }
                },
                "_categories_lower": {
                    "$map": {
                        "input": "$_categories_safe",
                        "as": "item",
                        "in": {
                            "$toLower": {
                                "$trim": {
                                    "input": {
                                        "$toString": "$$item",
                                    }
                                }
                            }
                        },
                    }
                },
            }
        },
    ]

    if preferred_categories:
        pipeline.append(
            {
                "$match": {
                    "$expr": {
                        "$or": [
                            {
                                "$and": [
                                    {"$gt": [{"$size": "$_raw_tags_lower"}, 0]},
                                    {
                                        "$gt": [
                                            {
                                                "$size": {
                                                    "$setIntersection": [
                                                        "$_raw_tags_lower",
                                                        preferred_categories,
                                                    ]
                                                }
                                            },
                                            0,
                                        ]
                                    },
                                ]
                            },
                            {
                                "$and": [
                                    {"$eq": [{"$size": "$_raw_tags_lower"}, 0]},
                                    {
                                        "$gt": [
                                            {
                                                "$size": {
                                                    "$setIntersection": [
                                                        "$_categories_lower",
                                                        preferred_categories,
                                                    ]
                                                }
                                            },
                                            0,
                                        ]
                                    },
                                ]
                            },
                        ]
                    }
                }
            }
        )

    pipeline.extend(
        [
            {"$sort": {"published_at": -1}},
            {"$skip": offset},
            {"$limit": limit},
            {
                "$project": {
                    "_raw_tags_safe": 0,
                    "_categories_safe": 0,
                    "_raw_tags_lower": 0,
                    "_categories_lower": 0,
                }
            },
        ]
    )
    return pipeline


def _get_articles_collection() -> Collection:
    config = load_config()
    return get_collection(config)


# ------------------ Routes ------------------
@app.get("/health")
def health() -> Dict[str, str]:
    return {"status": "ok"}


@app.get("/articles/feed")
def get_articles_feed(
    categories: List[str] = Query(default=[]),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
) -> Dict[str, Any]:
    normalized_categories = _normalize_values(categories)
    pipeline = _build_feed_pipeline(normalized_categories, limit, offset)

    collection = _get_articles_collection()
    docs = list(collection.aggregate(pipeline))

    return {
        "count": len(docs),
        "categories_applied": normalized_categories,
        "offset": offset,
        "articles": [_serialize_article(doc) for doc in docs],
    }
