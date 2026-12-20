"""Music Co - prototype track metadata service.

Uses ytmusicapi with an unauthenticated YTMusic() client for PUBLIC search only.
No YouTube Music API key, no authentication, no audio streaming.
Metadata-only: the Flutter app stores provider_track_id/title/artist/artwork.
"""

from __future__ import annotations

import os
from typing import Any

from fastapi import FastAPI, Query
from fastapi.middleware.cors import CORSMiddleware
from ytmusicapi import YTMusic

app = FastAPI(title="Music Co Metadata Service", version="1.0.0")

# The Flutter app (emulator/device/web) calls this directly during the prototype.
# Restrict with an explicit origin list before any real deployment.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET"],
    allow_headers=["*"],
)

_client: YTMusic | None = None


def get_client() -> YTMusic:
    """Lazily create one unauthenticated public-search client."""
    global _client
    if _client is None:
        _client = YTMusic()
    return _client


def parse_duration_ms(item: dict[str, Any]) -> int | None:
    """ytmusicapi returns either duration_seconds or a 'm:ss' string."""
    seconds = item.get("duration_seconds")
    if seconds is None:
        raw = item.get("duration")
        if isinstance(raw, str):
            try:
                parts = [int(p) for p in raw.split(":") if p.isdigit()]
                seconds = 0
                for part in parts:
                    seconds = seconds * 60 + part
            except ValueError:
                seconds = None
    if seconds in (None, 0):
        return None
    return int(seconds) * 1000


def to_track(item: dict[str, Any]) -> dict[str, Any]:
    """Map one ytmusicapi song result to the Flutter queue payload shape."""
    video_id = str(item.get("videoId") or "")
    artists = item.get("artists") or []
    artist = ", ".join(
        str(a.get("name")) for a in artists if a.get("name")
    ) or "Unknown artist"
    thumbnails = item.get("thumbnails") or []
    artwork_url = thumbnails[-1].get("url") if thumbnails else None

    return {
        "provider": "youtube_music",
        "provider_track_id": video_id,
        "title": str(item.get("title") or ""),
        "artist": artist,
        "artwork_url": artwork_url,
        "duration_ms": parse_duration_ms(item),
    }


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/search")
def search(
    q: str = Query(..., min_length=1, max_length=200),
    limit: int = Query(10, ge=1, le=25),
) -> dict[str, Any]:
    results = get_client().search(q, filter="songs", limit=limit)
    tracks = [to_track(item) for item in results if item.get("videoId")]
    return {"query": q, "count": len(tracks), "tracks": tracks}


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        app,
        host=os.getenv("HOST", "0.0.0.0"),
        port=int(os.getenv("PORT", "8000")),
    )
