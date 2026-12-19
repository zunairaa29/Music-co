# Phase 5 - RLS test checklist (Music Co)

Run these checks in the **dev** Supabase project after applying `supabase/migrations/002_rls_policies.sql`.

## Before testing
- [ ] Phase 3 is working: Clerk is connected as a third-party auth provider in Supabase (exact Clerk domain).
- [ ] You have 2 Clerk test accounts (User A, User B) and a way to test signed-out.
- [ ] Migration `001_initial_schema.sql` and `002_rls_policies.sql` were both run in SQL Editor.
- [ ] In Supabase Table Editor, confirm RLS is enabled for: `profiles`, `rooms`, `room_members`, `room_queue`, `messages`, `listening_state`, `compatibility_results`.

## Quick app test (fixes the error you saw)
- [ ] Run: `flutter run --dart-define-from-file=.env`
- [ ] Sign in as User A.
- [ ] Expected: no "Profile sync warning" and a row appears in `public.profiles` with `id` = User A's Clerk user ID.
- [ ] Tap sign out / sign in again. Expected: profile upsert still works (insert+update covered).

## Manual SQL checks (Supabase SQL Editor)
Use the SQL editor as the appropriate role where possible. For realistic checks, test through the app / API using real Clerk session tokens (RLS depends on `auth.jwt()->>'sub'`).

### Profiles
- [ ] Signed-in User A can insert/select/update **their own** profile row.
- [ ] Signed-in User A cannot update User B's profile row.
- [ ] Signed-out request cannot read/write profiles.

### Rooms / membership
- [ ] User A can create a room where `host_user_id` = their own Clerk ID.
- [ ] User A cannot create a room with someone else's `host_user_id`.
- [ ] User A can insert their own `room_members` row (join) for a room.
- [ ] User A cannot insert a `room_members` row with `user_id` = User B.
- [ ] User B cannot read room members/messages/queue/state for a room they have not joined.

### Messages
- [ ] User A (active member) can insert a message with `sender_user_id` = their own Clerk ID.
- [ ] User A cannot insert a message with `sender_user_id` = User B.
- [ ] Non-member cannot read or send messages in the room.

### Queue / listening state
- [ ] Active room member can read queue and listening state for their room.
- [ ] Active room member can insert queue item with their own `added_by_user_id`.
- [ ] Active room member can insert/update listening state with their own `updated_by_user_id`.
- [ ] Non-member cannot read/write queue or listening state.

### Compatibility results
- [ ] User A can read/insert a result where they are `user_a_id` or `user_b_id`.
- [ ] User C (not a participant) cannot read User A/B result.

## Safety checks
- [ ] No `service_role` key is used in Flutter code (only publishable/anon key + Clerk JWT access token).
- [ ] RLS remains enabled on all app tables (do not disable to bypass errors).
- [ ] Signed-out access is denied for protected data.

## Notes / follow-ups
- `rooms` SELECT is currently allowed for authenticated users (first-pass) so join-by-code flows are possible; tighten after join flow is finalized with Zunaira.
- Queue/listening "who can control playback" is permissive for active members; tighten to host-only if the team decides that rule.
- Add Storage RLS policies in Phase 9 if/when avatars are implemented.