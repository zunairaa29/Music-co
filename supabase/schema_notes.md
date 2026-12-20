# Music Co - Supabase schema notes (Phase 4)

This folder contains the Phase 4 database schema for Music Co. It is the source of truth for table names/fields that Flutter services and models should use.

## Files

- `supabase/migrations/001_initial_schema.sql` - initial schema migration (tables, constraints, indexes, comments).

## How to apply

### Option A: Supabase Dashboard (quickest for dev)
1. Open the Supabase project (dev) -> SQL Editor.
2. Paste the contents of `supabase/migrations/001_initial_schema.sql`.
3. Run it and verify tables/relationships in Table Editor.

### Option B: Supabase CLI (recommended once agreed)
1. Install and configure Supabase CLI for this repo (`supabase init` / link project) when the team agrees.
2. Place migrations in `supabase/migrations/` (this file follows that convention).
3. Apply with `supabase db push` (linked dev project) or the team's agreed migration workflow.

> Do not apply unreviewed schema changes directly to production. Use the dev Supabase project first.

## Design decisions (aligned with the workflow doc)

- **Auth identity:** Clerk is the auth provider. Clerk user IDs are stored as `text` (the Clerk JWT subject / `auth.jwt()->>'sub'`). Do **not** use `auth.uid()` as a UUID for Clerk users.
- **Internal IDs:** records like rooms/messages/queue rows use `uuid` (`gen_random_uuid()`).
- **Timestamps:** `timestamptz` stored in UTC (`timezone('utc', now())`).
- **RLS:** not included in this migration. Phase 5 must enable RLS and add policies before Flutter reads/writes user data through the Data API.
- **Scope:** covers the minimum end-to-end journey (profile -> room -> membership -> queue/chat/listening state) plus an optional `compatibility_results` table.

## Tables

| Table | Purpose | Key fields |
|---|---|---|
| `profiles` | One row per Clerk user | `id` (text PK, Clerk user ID), `email`, `display_name`, `username`, `avatar_path`, timestamps |
| `rooms` | Listening room | `id` (uuid), `code` (unique join code), `host_user_id` (text FK -> profiles), `status` (`waiting/active/ended`), timestamps |
| `room_members` | Room membership history | `room_id`, `user_id` (text FK -> profiles), `role` (`host/member`), `joined_at`, `left_at` |
| `room_queue` | Queued tracks | `room_id`, `added_by_user_id`, provider/track ids, title/artist/artwork/duration, `position`, `added_at` |
| `messages` | Room chat | `room_id`, `sender_user_id`, `message_text`, `created_at` |
| `listening_state` | Shared playback state (1 row per room) | `room_id` (PK/FK), `current_queue_item_id` (optional FK), `current_track_id`, `position_ms`, `is_playing`, `updated_by_user_id`, `updated_at` |
| `compatibility_results` | Optional saved compatibility score | `user_a_id`, `user_b_id`, `score`, `shared_genres` (jsonb), `details` (jsonb), `calculated_at` |

## Constraints / indexes worth noting

- `profiles.username` is unique case-insensitively (when not null).
- `rooms.code` is unique; `rooms.status` is constrained to `waiting|active|ended`.
- `room_members` allows one **active** membership per (room, user) via a partial unique index (`left_at is null`); membership history is preserved.
- `room_queue` has a composite index on `(room_id, position, added_at)` for queue ordering.
- `messages.message_text` is trimmed/non-empty and capped at 1000 chars.
- `listening_state.position_ms` and queue durations/positions are non-negative.
- `compatibility_results` stores a canonical pair (`user_a_id < user_b_id`) with a unique pair index and score 0-100.

## Compatibility with existing code

- `lib/features/authentication/services/supabase_auth_bridge.dart` upserts into `public.profiles` with `id`, `email`, `display_name` and `onConflict: 'id'`. The schema includes these columns (plus optional `username`, `avatar_path`, timestamps), so the existing bridge remains compatible.
- The Phase 3 POC used a `phase3_smoke_test` table; that table is not part of this schema and can be dropped separately when no longer needed.

## Open decisions to confirm with Zunaira / team

- Final field names for Dart models (camelCase mapping) and any extra profile fields needed by UI.
- Whether room `code` is generated client-side or via DB function/edge function (and its format/length).
- Queue control rule: host-only or any room member (affects Phase 5 RLS / Phase 7 service logic).
- Listening-state authority rule (e.g. host controls playback) to prevent conflicting updates.
- Whether `compatibility_results` is stored or computed on demand for the first release.
- Whether to adopt Supabase CLI now for migration workflow.

## Next phase (Phase 5)

Before wiring Flutter data access, enable RLS on every exposed table and add policies based on `(select auth.jwt() ->> 'sub')`. Do not use service-role keys in Flutter.

## Phase 7 notes (added later)

- `supabase/migrations/003_realtime_publication.sql` adds `messages`, `room_queue`, and `listening_state` to the `supabase_realtime` publication. Postgres Changes (Realtime) need this; RLS still applies to the events.
- Realtime lifecycle is handled in `lib/core/room_realtime_channel.dart`: subscribe per room, dedupe repeated events, and `close()` on leave/dispose.
- Decisions confirmed for this prototype: **all active room members** may add/remove/reorder queue tracks and update listening state (last-write-wins via `updated_at`). Chat history pages are **15 messages**.
- Track metadata comes from the prototype Python service in `backend/ytmusic` (ytmusicapi, unauthenticated public search). No API key, no audio streaming, metadata only. Flutter calls it via `lib/features/search/services/yt_music_metadata_service.dart`.