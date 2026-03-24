from __future__ import annotations

from datetime import datetime
from typing import Any, Dict, List

from fastapi import FastAPI, Query
from fastapi.middleware.cors import CORSMiddleware
from pymongo.collection import Collection

from rss_ingestor import get_collection, load_config


app = FastAPI(title="NewsApp Feed API", version="1.0.0")

# Keep CORS open for local dev across emulator/web targets.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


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
    }


def _build_feed_pipeline(preferred_categories: List[str], limit: int) -> List[Dict[str, Any]]:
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


@app.get("/health")
def health() -> Dict[str, str]:
    return {"status": "ok"}


@app.get("/articles/feed")
def get_articles_feed(
    categories: List[str] = Query(default=[]),
    limit: int = Query(default=20, ge=1, le=100),
) -> Dict[str, Any]:
    normalized_categories = _normalize_values(categories)
    pipeline = _build_feed_pipeline(normalized_categories, limit)

    collection = _get_articles_collection()
    docs = list(collection.aggregate(pipeline))

    return {
        "count": len(docs),
        "categories_applied": normalized_categories,
        "articles": [_serialize_article(doc) for doc in docs],
    }
