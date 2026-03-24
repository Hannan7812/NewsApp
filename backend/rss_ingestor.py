import hashlib
import logging
import os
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
from pymongo.errors import BulkWriteError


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
    }


def get_collection(config: Dict[str, Any]) -> Collection:
    client = MongoClient(config["mongodb_uri"], serverSelectionTimeoutMS=10000)
    client.admin.command("ping")
    collection = client[config["db_name"]][config["collection_name"]]

    collection.create_index([("published_at", DESCENDING)])
    collection.create_index([("link", ASCENDING)], unique=True)
    collection.create_index([("ingestion_id", ASCENDING)], unique=True)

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
    category_text = f"{title}\n{summary}\n{body or ''}"
    categories = classify_categories(raw_tags, category_text)

    if not categories:
        stats.invalid_skipped += 1
        return None

    return {
        "ingestion_id": ingestion_id(source, link),
        "source": source,
        "title": title,
        "link": link,
        "image_url": image_url,
        "summary": summary,
        "body": body,
        "categories": categories,
        "raw_tags": raw_tags,
        "published_at": published_at,
        "fetched_at": utc_now(),
    }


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
    collection = get_collection(config)
    stats = IngestStats()

    latest = latest_stored_date(collection)
    if latest is None:
        cutoff = utc_now() - timedelta(days=config["lookback_days_if_empty"])
        logging.info("Database empty, ingesting from last %s days (cutoff=%s)", config["lookback_days_if_empty"], cutoff)
    else:
        cutoff = latest
        logging.info("Latest stored article at %s, ingesting newer than cutoff", cutoff)

    candidate_docs: List[Dict[str, Any]] = []
    seen_links: Set[str] = set()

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

            doc = build_article_doc(
                source=source,
                entry=entry,
                published_at=published_at,
                timeout_seconds=config["http_timeout_seconds"],
                user_agent=config["user_agent"],
                stats=stats,
            )
            if doc:
                candidate_docs.append(doc)
                if link:
                    seen_links.add(link)

    write_articles(collection, candidate_docs, stats)

    logging.info("Run summary")
    logging.info("feeds_processed=%s", stats.feeds_processed)
    logging.info("entries_seen=%s", stats.entries_seen)
    logging.info("inserted=%s", stats.inserted)
    logging.info("old_or_equal_skipped=%s", stats.old_or_equal_skipped)
    logging.info("invalid_skipped=%s", stats.invalid_skipped)
    logging.info("duplicate_skipped=%s", stats.duplicate_skipped)
    logging.info("extraction_failures=%s", stats.extraction_failures)

    return 0


if __name__ == "__main__":
    raise SystemExit(ingest())
