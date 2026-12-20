# Music Co - ytmusicapi metadata service (prototype)

Small Python backend used **only for track metadata**. No audio streaming, no
API key, no authentication. Do not import `ytmusicapi` in Dart.

## Run locally

```powershell
cd backend\ytmusic
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python main.py
```

Default address: `http://0.0.0.0:8000`

## Endpoints

- `GET /health` -> `{"status": "ok"}`
- `GET /search?q=...&limit=10` ->
  ```json
  {
    "query": "...",
    "count": 2,
    "tracks": [
      {
        "provider": "youtube_music",
        "provider_track_id": "VIDEO_ID",
        "title": "...",
        "artist": "...",
        "artwork_url": "https://...",
        "duration_ms": 222000
      }
    ]
  }
  ```

## Flutter connection

The app uses `lib/features/search/services/yt_music_metadata_service.dart`.
Point it at your machine with a dart-define:

```powershell
flutter run --dart-define-from-file=.env `
  --dart-define=YTMUSIC_API_BASE_URL=http://192.168.1.10:8000
```

- Android emulator: `http://10.0.2.2:8000` (default)
- Real device: use your computer's LAN IP
- Web/Chrome: `http://localhost:8000`

## Prototype limits / TODO

- Public search only (`YTMusic()` unauthenticated).
- Metadata only (title, artist, artwork, duration, video id) - **no playable audio**.
- CORS is open (`*`) for prototyping; restrict before deployment.
- Respect YouTube Music terms; no commercial streaming license yet.
- Avoid search spam: cache results or add rate limiting before production.
