import hashlib
import json
import logging
import os
import re
import time
import argparse
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from email.utils import parsedate_to_datetime
from typing import Any, Dict, Iterable, List, Optional, Set, Tuple

import feedparser
import requests
import trafilatura
from bs4 import BeautifulSoup
from dateutil import parser as date_parser
from dotenv import load_dotenv
from pymongo import ASCENDING, DESCENDING, MongoClient
from pymongo.collection import Collection
from pymongo.errors import BulkWriteError, OperationFailure


TAXONOMY = [
    "Politics",
    "Technology",
    "Science",
    "Business",
    "Health",
    "Entertainment",
    "Sports",
    "Environment",
    "Education",
    "World News",
]

# One official general feed per outlet as requested.
FEEDS = {
    "BBC": "https://feeds.bbci.co.uk/news/rss.xml",
    "CNN": "http://rss.cnn.com/rss/edition.rss",
    "Dawn": "https://www.dawn.com/feeds/home",
    "Business Recorder": "https://www.brecorder.com/feed",
    "New York Times": "https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml",
}

CATEGORY_KEYWORDS = {
    "Politics": {
        "politics",
        "parliament",
        "election",
        "government",
        "minister",
        "senate",
        "congress",
        "policy",
        "diplomat",
        "president",
        "prime minister",
    },
    "Technology": {
        "technology",
        "ai",
        "software",
        "hardware",
        "startup",
        "app",
        "cyber",
        "robot",
        "chip",
        "internet",
    },
    "Science": {
        "science",
        "research",
        "scientist",
        "space",
        "nasa",
        "laboratory",
        "experiment",
        "physics",
        "biology",
        "chemistry",
    },
    "Business": {
        "business",
        "economy",
        "market",
        "finance",
        "stock",
        "trade",
        "inflation",
        "bank",
        "investment",
        "industry",
    },
    "Health": {
        "health",
        "medical",
        "hospital",
        "disease",
        "doctor",
        "vaccine",
        "public health",
        "covid",
        "wellness",
        "medicine",
    },
    "Entertainment": {
        "entertainment",
        "movie",
        "film",
        "music",
        "celebrity",
        "series",
        "theater",
        "showbiz",
        "tv",
        "festival",
    },
    "Sports": {
        "sport",
        "sports",
        "football",
        "cricket",
        "soccer",
        "tennis",
        "olympic",
        "nba",
        "fifa",
        "match",
    },
    "Environment": {
        "environment",
        "climate",
        "emissions",
        "sustainability",
        "wildlife",
        "pollution",
        "renewable",
        "conservation",
        "carbon",
        "weather crisis",
    },
    "Education": {
        "education",
        "school",
        "college",
        "university",
        "student",
        "teacher",
        "curriculum",
        "exam",
        "scholarship",
        "campus",
    },
    "World News": {
        "world",
        "international",
        "global",
        "breaking",
        "conflict",
        "war",
        "diplomacy",
        "summit",
        "nation",
    },
}


@dataclass
class IngestStats:
    feeds_processed: int = 0
    entries_seen: int = 0
    old_or_equal_skipped: int = 0
    invalid_skipped: int = 0
    inserted: int = 0
    duplicate_skipped: int = 0
    extraction_failures: int = 0
    enrichment_calls: int = 0
    enrichment_failures: int = 0
    backfill_updated: int = 0
    rate_limited_stops: int = 0


ALLOWED_POLITICAL_LEANS = {"leftist", "rightist", "neutral"}
ALLOWED_SENTIMENTS = {"optimistic", "pessimistic", "neutral"}


class RateLimitStopError(Exception):
    pass


class GroqRateLimiter:
    def __init__(self, min_interval_seconds: float) -> None:
        self.min_interval_seconds = max(0.0, min_interval_seconds)
        self._last_call_started_at: Optional[float] = None

    def wait_for_next_call(self) -> None:
        if self._last_call_started_at is None:
            self._last_call_started_at = time.monotonic()
            return

        elapsed = time.monotonic() - self._last_call_started_at
        remaining = self.min_interval_seconds - elapsed
        if remaining > 0:
            time.sleep(remaining)

        self._last_call_started_at = time.monotonic()


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


def setup_logging() -> None:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(message)s",
    )


def load_config() -> Dict[str, Any]:
    load_dotenv()

    mongodb_uri = os.getenv("MONGODB_URI")
    if not mongodb_uri:
        raise ValueError("Missing required env var MONGODB_URI")

    return {
        "mongodb_uri": mongodb_uri,
        "db_name": os.getenv("MONGODB_DB_NAME", "NewsApp"),
        "collection_name": os.getenv("MONGODB_COLLECTION_NAME", "articles"),
        "lookback_days_if_empty": int(os.getenv("LOOKBACK_DAYS_IF_EMPTY", "5")),
        "http_timeout_seconds": int(os.getenv("HTTP_TIMEOUT_SECONDS", "15")),
        "user_agent": os.getenv("USER_AGENT", "NewsApp-RSS-Ingestor/1.0"),
        "groq_api_key": os.getenv("GROQ_API_KEY", "").strip(),
        "groq_model": os.getenv("GROQ_MODEL", "llama-3.1-8b-instant").strip(),
        "groq_endpoint": os.getenv("GROQ_ENDPOINT", "https://api.groq.com/openai/v1/chat/completions").strip(),
        "groq_timeout_seconds": int(os.getenv("GROQ_TIMEOUT_SECONDS", "30")),
        "groq_max_retries": int(os.getenv("GROQ_MAX_RETRIES", "3")),
        "groq_retry_delay_seconds": float(os.getenv("GROQ_RETRY_DELAY_SECONDS", "2")),
        "groq_call_spacing_seconds": float(os.getenv("GROQ_CALL_SPACING_SECONDS", "5")),
    }


def _article_schema_validator() -> Dict[str, Any]:
    return {
        "$jsonSchema": {
            "bsonType": "object",
            "required": [
                "ingestion_id",
                "source",
                "title",
                "link",
                "summary",
                "categories",
                "category_source",
                "raw_tags",
                "published_at",
                "fetched_at",
                "political-lean",
                "sentiment",
                "Key-entities",
                "PositiveKeywords",
                "NegativeKeywords",
                "LeftistKeywords",
                "RightistKeywords",
                "SentimentScore",
                "PoliticalLeanScore",
            ],
            "properties": {
                "ingestion_id": {"bsonType": "string"},
                "source": {"bsonType": "string"},
                "title": {"bsonType": "string"},
                "link": {"bsonType": "string"},
                "summary": {"bsonType": "string"},
                "body": {"bsonType": ["string", "null"]},
                "categories": {"bsonType": "array"},
                "category_source": {"enum": ["groq", "fallback"]},
                "raw_tags": {"bsonType": "array"},
                "published_at": {"bsonType": "date"},
                "fetched_at": {"bsonType": "date"},
                "political-lean": {"enum": ["leftist", "rightist", "neutral"]},
                "sentiment": {"enum": ["optimistic", "pessimistic", "neutral"]},
                "Key-entities": {"bsonType": "array"},
                "PositiveKeywords": {"bsonType": "array"},
                "NegativeKeywords": {"bsonType": "array"},
                "LeftistKeywords": {"bsonType": "array"},
                "RightistKeywords": {"bsonType": "array"},
                "SentimentScore": {
                    "bsonType": "object",
                    "required": ["optimistic", "pessimistic", "neutral"],
                },
                "PoliticalLeanScore": {
                    "bsonType": "object",
                    "required": ["leftist", "rightist", "neutral"],
                },
            },
        }
    }


def ensure_collection_validation(collection: Collection) -> None:
    try:
        collection.database.command(
            {
                "collMod": collection.name,
                "validator": _article_schema_validator(),
                "validationLevel": "moderate",
                "validationAction": "error",
            }
        )
    except OperationFailure as exc:
        logging.warning("Unable to apply collection validator: %s", exc)


def get_collection(config: Dict[str, Any], *, enforce_schema: bool = False) -> Collection:
    client = MongoClient(config["mongodb_uri"], serverSelectionTimeoutMS=10000)
    client.admin.command("ping")
    collection = client[config["db_name"]][config["collection_name"]]

    collection.create_index([("published_at", DESCENDING)])
    collection.create_index([("link", ASCENDING)], unique=True)
    collection.create_index([("ingestion_id", ASCENDING)], unique=True)

    if enforce_schema:
        ensure_collection_validation(collection)

    return collection


def latest_stored_date(collection: Collection) -> Optional[datetime]:
    latest = collection.find_one(sort=[("published_at", DESCENDING)])
    if not latest:
        return None

    published_at = latest.get("published_at")
    if isinstance(published_at, datetime):
        return published_at if published_at.tzinfo else published_at.replace(tzinfo=timezone.utc)

    return None


def parse_entry_datetime(entry: Dict[str, Any]) -> Optional[datetime]:
    for key in ("published_parsed", "updated_parsed"):
        time_struct = entry.get(key)
        if time_struct:
            try:
                dt = datetime(*time_struct[:6], tzinfo=timezone.utc)
                return dt
            except Exception:
                pass

    for key in ("published", "updated", "pubDate"):
        value = entry.get(key)
        if not value:
            continue

        try:
            dt = parsedate_to_datetime(value)
            return dt.astimezone(timezone.utc) if dt.tzinfo else dt.replace(tzinfo=timezone.utc)
        except Exception:
            pass

        try:
            dt = date_parser.parse(value)
            return dt.astimezone(timezone.utc) if dt.tzinfo else dt.replace(tzinfo=timezone.utc)
        except Exception:
            pass

    return None


def extract_summary(entry: Dict[str, Any]) -> str:
    summary = entry.get("summary") or entry.get("description")
    if summary:
        return BeautifulSoup(summary, "html.parser").get_text(" ", strip=True)

    content = entry.get("content")
    if isinstance(content, list) and content:
        value = content[0].get("value")
        if value:
            return BeautifulSoup(value, "html.parser").get_text(" ", strip=True)

    return ""


def extract_feed_image(entry: Dict[str, Any], page_html: Optional[str]) -> Optional[str]:
    media_content = entry.get("media_content")
    if isinstance(media_content, list):
        for item in media_content:
            url = item.get("url")
            if url:
                return url

    media_thumbnail = entry.get("media_thumbnail")
    if isinstance(media_thumbnail, list):
        for item in media_thumbnail:
            url = item.get("url")
            if url:
                return url

    links = entry.get("links")
    if isinstance(links, list):
        for link in links:
            href = link.get("href")
            mime_type = (link.get("type") or "").lower()
            rel = (link.get("rel") or "").lower()
            if href and ("image" in mime_type or rel == "enclosure"):
                return href

    if page_html:
        soup = BeautifulSoup(page_html, "html.parser")
        og_image = soup.find("meta", attrs={"property": "og:image"})
        if og_image and og_image.get("content"):
            return og_image["content"]

        twitter_image = soup.find("meta", attrs={"name": "twitter:image"})
        if twitter_image and twitter_image.get("content"):
            return twitter_image["content"]

        first_img = soup.find("img")
        if first_img and first_img.get("src"):
            return first_img["src"]

    return None


def extract_article_body(url: str, timeout_seconds: int, user_agent: str) -> Tuple[Optional[str], Optional[str], bool]:
    headers = {"User-Agent": user_agent}

    try:
        response = requests.get(url, headers=headers, timeout=timeout_seconds)
        response.raise_for_status()
        html = response.text
    except Exception as exc:
        logging.warning("Failed to fetch article page %s: %s", url, exc)
        return None, None, True

    body = None
    try:
        body = trafilatura.extract(html, include_comments=False, include_tables=False)
    except Exception as exc:
        logging.warning("Trafilatura extraction failed %s: %s", url, exc)

    image = extract_feed_image({}, html)
    return body, image, body is None


def normalize_raw_tags(entry: Dict[str, Any]) -> List[str]:
    tags: List[str] = []
    for tag in entry.get("tags", []) or []:
        term = tag.get("term")
        if term:
            tags.append(str(term).strip())
    return [t for t in tags if t]


def classify_categories(raw_tags: List[str], text: str) -> List[str]:
    normalized: Set[str] = set()

    tag_blob = " ".join(raw_tags).lower()
    text_blob = text.lower()

    for category, keywords in CATEGORY_KEYWORDS.items():
        if any(keyword in tag_blob for keyword in keywords):
            normalized.add(category)

    if not normalized:
        for category, keywords in CATEGORY_KEYWORDS.items():
            if any(keyword in text_blob for keyword in keywords):
                normalized.add(category)

    if not normalized:
        normalized.add("World News")

    return [category for category in TAXONOMY if category in normalized]


def ingestion_id(source: str, link: str) -> str:
    digest = hashlib.sha256(f"{source}|{link}".encode("utf-8")).hexdigest()
    return digest


def _to_str_list(value: Any) -> List[str]:
    if not isinstance(value, list):
        return []

    cleaned: List[str] = []
    seen: Set[str] = set()
    for item in value:
        text = str(item).strip()
        if not text:
            continue
        normalized = text.lower()
        if normalized in seen:
            continue
        seen.add(normalized)
        cleaned.append(text)
    return cleaned


def _extract_json_payload(content: str) -> Optional[Dict[str, Any]]:
    stripped = content.strip()
    if not stripped:
        return None

    try:
        payload = json.loads(stripped)
        return payload if isinstance(payload, dict) else None
    except json.JSONDecodeError:
        pass

    fenced_match = re.search(r"```(?:json)?\s*(\{.*?\})\s*```", content, flags=re.DOTALL | re.IGNORECASE)
    if fenced_match:
        try:
            payload = json.loads(fenced_match.group(1))
            return payload if isinstance(payload, dict) else None
        except json.JSONDecodeError:
            pass

    start = content.find("{")
    end = content.rfind("}")
    if start != -1 and end != -1 and end > start:
        snippet = content[start : end + 1]
        try:
            payload = json.loads(snippet)
            return payload if isinstance(payload, dict) else None
        except json.JSONDecodeError:
            return None

    return None


def _normalize_political_lean(value: Any) -> str:
    text = str(value or "").strip().lower()
    if text in ALLOWED_POLITICAL_LEANS:
        return text
    if text in {"left", "liberal", "progressive"}:
        return "leftist"
    if text in {"right", "conservative"}:
        return "rightist"
    return "neutral"


def _normalize_sentiment(value: Any) -> str:
    text = str(value or "").strip().lower()
    if text in ALLOWED_SENTIMENTS:
        return text
    if text in {"positive", "hopeful"}:
        return "optimistic"
    if text in {"negative", "bleak"}:
        return "pessimistic"
    return "neutral"


def _normalize_categories(value: Any) -> List[str]:
    if not isinstance(value, list):
        return ["World News"]

    taxonomy_map = {category.lower(): category for category in TAXONOMY}
    normalized: List[str] = []
    seen: Set[str] = set()

    for item in value:
        text = str(item or "").strip().lower()
        if not text:
            continue
        canonical = taxonomy_map.get(text)
        if not canonical or canonical in seen:
            continue
        seen.add(canonical)
        normalized.append(canonical)

    return normalized or ["World News"]


def _compute_distribution(count_a: int, count_b: int, labels: Tuple[str, str, str]) -> Dict[str, float]:
    a = max(0, int(count_a))
    b = max(0, int(count_b))

    # Laplace smoothing keeps outputs stable and yields 33/33/33 when all keyword lists are empty.
    total = a + b + 3
    first = round(((a + 1) / total) * 100, 2)
    second = round(((b + 1) / total) * 100, 2)
    third = round(max(0.0, 100.0 - first - second), 2)

    return {
        labels[0]: first,
        labels[1]: second,
        labels[2]: third,
    }


def _default_analysis() -> Dict[str, Any]:
    return {
        "categories": ["World News"],
        "category_source": "fallback",
        "political-lean": "neutral",
        "sentiment": "neutral",
        "Key-entities": [],
        "PositiveKeywords": [],
        "NegativeKeywords": [],
        "LeftistKeywords": [],
        "RightistKeywords": [],
        "SentimentScore": {
            "optimistic": 33.33,
            "pessimistic": 33.33,
            "neutral": 33.34,
        },
        "PoliticalLeanScore": {
            "leftist": 33.33,
            "rightist": 33.33,
            "neutral": 33.34,
        },
    }


def _enrichment_prompt(title: str, summary: str, body: Optional[str], source: str) -> str:
    text_blob = f"Title: {title}\nSource: {source}\nSummary: {summary}\nBody: {body or ''}"
    text_blob = text_blob[:7000]

    return (
        "You are a precise news-analysis assistant. "
        "Analyze the following article and return ONLY valid JSON with these exact keys and no extras:\n"
        "categories: array using only these values [Politics, Technology, Science, Business, Health, Entertainment, Sports, Environment, Education, World News]\n"
        "political-lean: one of [leftist, rightist, neutral]\n"
        "sentiment: one of [optimistic, pessimistic, neutral]\n"
        "Key-entities: array of key people, organizations, places, institutions, or notable entities\n"
        "PositiveKeywords: array of words/phrases used in a positive connotation\n"
        "NegativeKeywords: array of words/phrases used in a negative connotation\n"
        "LeftistKeywords: array of words/phrases indicating left-leaning framing\n"
        "RightistKeywords: array of words/phrases indicating right-leaning framing\n"
        "Rules:\n"
        "- Return strict JSON object only. No markdown.\n"
        "- categories must contain one or more values from the allowed taxonomy only.\n"
        "- Use empty arrays when not enough evidence.\n"
        "- Keep values concise and factual.\n\n"
        f"Article:\n{text_blob}"
    )


def _call_groq_analysis(
    *,
    title: str,
    summary: str,
    body: Optional[str],
    source: str,
    config: Dict[str, Any],
    rate_limiter: GroqRateLimiter,
    stats: IngestStats,
) -> Dict[str, Any]:
    api_key = config.get("groq_api_key", "")
    if not api_key:
        return _default_analysis()

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }

    payload = {
        "model": config["groq_model"],
        "temperature": 0,
        "response_format": {"type": "json_object"},
        "messages": [
            {
                "role": "system",
                "content": "Return only valid JSON. No prose.",
            },
            {
                "role": "user",
                "content": _enrichment_prompt(title, summary, body, source),
            },
        ],
    }

    max_retries = max(1, int(config["groq_max_retries"]))
    retry_delay = max(0.0, float(config["groq_retry_delay_seconds"]))

    last_error: Optional[str] = None
    for attempt in range(1, max_retries + 1):
        rate_limiter.wait_for_next_call()
        stats.enrichment_calls += 1

        try:
            response = requests.post(
                config["groq_endpoint"],
                headers=headers,
                json=payload,
                timeout=int(config["groq_timeout_seconds"]),
            )
            if response.status_code == 429:
                stats.rate_limited_stops += 1
                raise RateLimitStopError("Groq API returned 429 rate limit")
            response.raise_for_status()

            data = response.json()
            choices = data.get("choices")
            if not isinstance(choices, list) or not choices:
                raise ValueError("Groq response missing choices")

            message = choices[0].get("message") or {}
            content = str(message.get("content") or "")
            parsed = _extract_json_payload(content)
            if parsed is None:
                raise ValueError("Groq returned non-JSON payload")

            categories = _normalize_categories(parsed.get("categories"))
            political_lean = _normalize_political_lean(parsed.get("political-lean"))
            sentiment = _normalize_sentiment(parsed.get("sentiment"))
            key_entities = _to_str_list(parsed.get("Key-entities"))
            positive = _to_str_list(parsed.get("PositiveKeywords"))
            negative = _to_str_list(parsed.get("NegativeKeywords"))
            leftist = _to_str_list(parsed.get("LeftistKeywords"))
            rightist = _to_str_list(parsed.get("RightistKeywords"))

            sentiment_score = _compute_distribution(
                len(positive),
                len(negative),
                ("optimistic", "pessimistic", "neutral"),
            )
            political_score = _compute_distribution(
                len(leftist),
                len(rightist),
                ("leftist", "rightist", "neutral"),
            )

            return {
                "categories": categories,
                "category_source": "groq",
                "political-lean": political_lean,
                "sentiment": sentiment,
                "Key-entities": key_entities,
                "PositiveKeywords": positive,
                "NegativeKeywords": negative,
                "LeftistKeywords": leftist,
                "RightistKeywords": rightist,
                "SentimentScore": sentiment_score,
                "PoliticalLeanScore": political_score,
            }
        except RateLimitStopError:
            raise
        except Exception as exc:
            last_error = str(exc)
            if attempt < max_retries:
                time.sleep(retry_delay)

    stats.enrichment_failures += 1
    logging.warning("Groq analysis failed after retries: %s", last_error)
    return _default_analysis()


def build_enrichment_fields(
    *,
    title: str,
    summary: str,
    body: Optional[str],
    source: str,
    config: Dict[str, Any],
    rate_limiter: GroqRateLimiter,
    stats: IngestStats,
) -> Dict[str, Any]:
    return _call_groq_analysis(
        title=title,
        summary=summary,
        body=body,
        source=source,
        config=config,
        rate_limiter=rate_limiter,
        stats=stats,
    )


def fetch_feed_entries(url: str, timeout_seconds: int, user_agent: str) -> Iterable[Dict[str, Any]]:
    headers = {"User-Agent": user_agent}
    response = requests.get(url, headers=headers, timeout=timeout_seconds)
    response.raise_for_status()

    parsed = feedparser.parse(response.content)
    if parsed.get("bozo"):
        logging.warning("Feed parser bozo warning for %s: %s", url, parsed.get("bozo_exception"))

    return parsed.entries


def build_article_doc(
    source: str,
    entry: Dict[str, Any],
    published_at: datetime,
    timeout_seconds: int,
    user_agent: str,
    config: Dict[str, Any],
    rate_limiter: GroqRateLimiter,
    stats: IngestStats,
) -> Optional[Dict[str, Any]]:
    title = (entry.get("title") or "").strip()
    link = (entry.get("link") or "").strip()
    summary = extract_summary(entry)

    if not title or not link or not summary:
        stats.invalid_skipped += 1
        return None

    body, page_image, body_failed = extract_article_body(link, timeout_seconds, user_agent)
    if body_failed:
        stats.extraction_failures += 1

    image_url = extract_feed_image(entry, None) or page_image

    raw_tags = normalize_raw_tags(entry)

    enrichment_fields = build_enrichment_fields(
        title=title,
        summary=summary,
        body=body,
        source=source,
        config=config,
        rate_limiter=rate_limiter,
        stats=stats,
    )

    return {
        "ingestion_id": ingestion_id(source, link),
        "source": source,
        "title": title,
        "link": link,
        "image_url": image_url,
        "summary": summary,
        "body": body,
        "categories": enrichment_fields.get("categories", ["World News"]),
        "raw_tags": raw_tags,
        "published_at": published_at,
        "fetched_at": utc_now(),
        **enrichment_fields,
    }


def needs_enrichment(doc: Dict[str, Any]) -> bool:
    required_fields = [
        "categories",
        "category_source",
        "political-lean",
        "sentiment",
        "Key-entities",
        "PositiveKeywords",
        "NegativeKeywords",
        "LeftistKeywords",
        "RightistKeywords",
        "SentimentScore",
        "PoliticalLeanScore",
    ]
    if any(field not in doc for field in required_fields):
        return True
    return str(doc.get("category_source") or "").strip().lower() != "groq"


def backfill_existing_articles(collection: Collection, config: Dict[str, Any], stats: IngestStats) -> None:
    logging.info("Starting backfill for existing documents missing Groq-derived enrichment fields")
    rate_limiter = GroqRateLimiter(config["groq_call_spacing_seconds"])

    query = {
        "$or": [
            {"political-lean": {"$exists": False}},
            {"sentiment": {"$exists": False}},
            {"category_source": {"$exists": False}},
            {"category_source": {"$ne": "groq"}},
            {"Key-entities": {"$exists": False}},
            {"PositiveKeywords": {"$exists": False}},
            {"NegativeKeywords": {"$exists": False}},
            {"LeftistKeywords": {"$exists": False}},
            {"RightistKeywords": {"$exists": False}},
            {"SentimentScore": {"$exists": False}},
            {"PoliticalLeanScore": {"$exists": False}},
            {"categories": {"$exists": False}},
        ]
    }

    cursor = collection.find(query)
    for doc in cursor:
        if not needs_enrichment(doc):
            continue

        title = str(doc.get("title") or "").strip()
        summary = str(doc.get("summary") or "").strip()
        body = str(doc.get("body") or "").strip() if doc.get("body") else None
        source = str(doc.get("source") or "Unknown")

        if not title or not summary:
            continue

        try:
            enrichment_fields = build_enrichment_fields(
                title=title,
                summary=summary,
                body=body,
                source=source,
                config=config,
                rate_limiter=rate_limiter,
                stats=stats,
            )
        except RateLimitStopError:
            logging.warning("Stopping backfill early due to 429 rate limit; already-updated docs are preserved")
            break

        result = collection.update_one(
            {"_id": doc["_id"]},
            {
                "$set": {
                    **enrichment_fields,
                    "analysis_updated_at": utc_now(),
                }
            },
        )
        if result.modified_count:
            stats.backfill_updated += 1


def write_articles(collection: Collection, docs: List[Dict[str, Any]], stats: IngestStats) -> None:
    if not docs:
        return

    try:
        result = collection.insert_many(docs, ordered=False)
        stats.inserted += len(result.inserted_ids)
    except BulkWriteError as exc:
        write_errors = exc.details.get("writeErrors", [])
        duplicate_count = 0

        for err in write_errors:
            if err.get("code") == 11000:
                duplicate_count += 1

        stats.duplicate_skipped += duplicate_count
        stats.inserted += len(docs) - len(write_errors)

        non_duplicate_errors = [e for e in write_errors if e.get("code") != 11000]
        if non_duplicate_errors:
            raise


def ingest() -> int:
    setup_logging()
    config = load_config()
    collection = get_collection(config, enforce_schema=True)
    stats = IngestStats()
    rate_limiter = GroqRateLimiter(config["groq_call_spacing_seconds"])

    latest = latest_stored_date(collection)
    if latest is None:
        cutoff = utc_now() - timedelta(days=config["lookback_days_if_empty"])
        logging.info("Database empty, ingesting from last %s days (cutoff=%s)", config["lookback_days_if_empty"], cutoff)
    else:
        cutoff = latest
        logging.info("Latest stored article at %s, ingesting newer than cutoff", cutoff)

    candidate_docs: List[Dict[str, Any]] = []
    seen_links: Set[str] = set()
    stop_due_to_rate_limit = False

    for source, feed_url in FEEDS.items():
        stats.feeds_processed += 1
        logging.info("Fetching feed: %s (%s)", source, feed_url)

        try:
            entries = fetch_feed_entries(
                feed_url,
                timeout_seconds=config["http_timeout_seconds"],
                user_agent=config["user_agent"],
            )
        except Exception as exc:
            logging.error("Failed to fetch feed %s: %s", source, exc)
            continue

        for entry in entries:
            stats.entries_seen += 1
            published_at = parse_entry_datetime(entry)
            if not published_at:
                stats.invalid_skipped += 1
                continue

            published_at = published_at.astimezone(timezone.utc)
            if published_at <= cutoff:
                stats.old_or_equal_skipped += 1
                continue

            link = (entry.get("link") or "").strip()
            if link and link in seen_links:
                stats.duplicate_skipped += 1
                continue

            try:
                doc = build_article_doc(
                    source=source,
                    entry=entry,
                    published_at=published_at,
                    timeout_seconds=config["http_timeout_seconds"],
                    user_agent=config["user_agent"],
                    config=config,
                    rate_limiter=rate_limiter,
                    stats=stats,
                )
            except RateLimitStopError:
                logging.warning("Stopping ingest early due to 429 rate limit; writing successfully prepared docs")
                stop_due_to_rate_limit = True
                break

            if doc:
                candidate_docs.append(doc)
                if link:
                    seen_links.add(link)

        if stop_due_to_rate_limit:
            break

    write_articles(collection, candidate_docs, stats)

    logging.info("Run summary")
    logging.info("feeds_processed=%s", stats.feeds_processed)
    logging.info("entries_seen=%s", stats.entries_seen)
    logging.info("inserted=%s", stats.inserted)
    logging.info("old_or_equal_skipped=%s", stats.old_or_equal_skipped)
    logging.info("invalid_skipped=%s", stats.invalid_skipped)
    logging.info("duplicate_skipped=%s", stats.duplicate_skipped)
    logging.info("extraction_failures=%s", stats.extraction_failures)
    logging.info("enrichment_calls=%s", stats.enrichment_calls)
    logging.info("enrichment_failures=%s", stats.enrichment_failures)
    logging.info("rate_limited_stops=%s", stats.rate_limited_stops)

    return 0


def backfill_command() -> int:
    setup_logging()
    config = load_config()
    collection = get_collection(config, enforce_schema=True)
    stats = IngestStats()

    backfill_existing_articles(collection, config, stats)

    logging.info("Backfill summary")
    logging.info("backfill_updated=%s", stats.backfill_updated)
    logging.info("enrichment_calls=%s", stats.enrichment_calls)
    logging.info("enrichment_failures=%s", stats.enrichment_failures)
    logging.info("rate_limited_stops=%s", stats.rate_limited_stops)

    return 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="RSS ingest and enrichment pipeline")
    parser.add_argument(
        "--mode",
        choices=["ingest", "backfill", "both"],
        default="ingest",
        help="ingest new articles, backfill existing articles, or run both",
    )
    args = parser.parse_args()

    if args.mode == "ingest":
        raise SystemExit(ingest())
    if args.mode == "backfill":
        raise SystemExit(backfill_command())

    ingest_code = ingest()
    if ingest_code != 0:
        raise SystemExit(ingest_code)
    raise SystemExit(backfill_command())
