-- Music Co - Phase 5: Row Level Security (RLS)
-- Run this in the DEV Supabase project (SQL Editor) after 001_initial_schema.sql.
--
-- IMPORTANT:
-- - Clerk user IDs are TEXT (JWT subject). Use: (select auth.jwt() ->> 'sub')
-- - Do NOT use auth.uid() for Clerk IDs.
-- - Never use service_role / owner access in Flutter.
-- - These policies are a safe first-pass for the first end-to-end journey.
--   Review/adjust with Zunaira before production (especially rooms/queue authority).

-- ---------------------------------------------------------------------------
-- Helper: is the current Clerk user an active member of a room?
-- (SECURITY DEFINER avoids RLS recursion when policies reference room_members.)
-- ---------------------------------------------------------------------------
create or replace function public.is_room_member(p_room_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.room_members rm
    where rm.room_id = p_room_id
      and rm.user_id = (select auth.jwt() ->> 'sub')
      and rm.left_at is null
  );
$$;

revoke all on function public.is_room_member(uuid) from public;
grant execute on function public.is_room_member(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Enable RLS on every app table exposed through the Data API
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.rooms enable row level security;
alter table public.room_members enable row level security;
alter table public.room_queue enable row level security;
alter table public.messages enable row level security;
alter table public.listening_state enable row level security;
alter table public.compatibility_results enable row level security;

-- ---------------------------------------------------------------------------
-- PROFILES
-- Users manage their own profile. Other signed-in users can read profiles
-- (needed for names/avatars in rooms/chat). Tighten later if needed.
-- ---------------------------------------------------------------------------
drop policy if exists "profiles: owner can insert" on public.profiles;
create policy "profiles: owner can insert"
on public.profiles for insert to authenticated
with check ((select auth.jwt() ->> 'sub') = id);

drop policy if exists "profiles: owner can select" on public.profiles;
create policy "profiles: owner can select"
on public.profiles for select to authenticated
using ((select auth.jwt() ->> 'sub') = id);

drop policy if exists "profiles: authenticated can select" on public.profiles;
create policy "profiles: authenticated can select"
on public.profiles for select to authenticated
using (true);

drop policy if exists "profiles: owner can update" on public.profiles;
create policy "profiles: owner can update"
on public.profiles for update to authenticated
using ((select auth.jwt() ->> 'sub') = id)
with check ((select auth.jwt() ->> 'sub') = id);

-- No delete policy: profiles are not deleted by clients in this phase.

-- ---------------------------------------------------------------------------
-- ROOMS
-- Host creates/manages the room. Members can read it.
-- NOTE: "join by code" requires knowing the room id/code. For the first pass,
-- authenticated users may read rooms; tighten to member/host-only once the
-- join flow is finalized with Zunaira.
-- ---------------------------------------------------------------------------
drop policy if exists "rooms: host can insert" on public.rooms;
create policy "rooms: host can insert"
on public.rooms for insert to authenticated
with check ((select auth.jwt() ->> 'sub') = host_user_id);

drop policy if exists "rooms: authenticated can select" on public.rooms;
create policy "rooms: authenticated can select"
on public.rooms for select to authenticated
using (true);

drop policy if exists "rooms: host can update" on public.rooms;
create policy "rooms: host can update"
on public.rooms for update to authenticated
using ((select auth.jwt() ->> 'sub') = host_user_id)
with check ((select auth.jwt() ->> 'sub') = host_user_id);

drop policy if exists "rooms: host can delete" on public.rooms;
create policy "rooms: host can delete"
on public.rooms for delete to authenticated
using ((select auth.jwt() ->> 'sub') = host_user_id);

-- ---------------------------------------------------------------------------
-- ROOM MEMBERS
-- A user can join as themselves. Members can see members of rooms they belong to.
-- Users can leave (update their own row). Host can manage memberships.
-- ---------------------------------------------------------------------------
drop policy if exists "room_members: user can join as self" on public.room_members;
create policy "room_members: user can join as self"
on public.room_members for insert to authenticated
with check (
  (select auth.jwt() ->> 'sub') = user_id
  and (
    -- normal member joining themselves
    role = 'member'
    -- or host creating their own host membership for a room they host
    or (
      role = 'host'
      and exists (
        select 1 from public.rooms r
        where r.id = room_id
          and r.host_user_id = (select auth.jwt() ->> 'sub')
      )
    )
  )
);

drop policy if exists "room_members: members can select" on public.room_members;
create policy "room_members: members can select"
on public.room_members for select to authenticated
using (
  public.is_room_member(room_id)
  or exists (
    select 1 from public.rooms r
    where r.id = room_id
      and r.host_user_id = (select auth.jwt() ->> 'sub')
  )
);

drop policy if exists "room_members: user can update self" on public.room_members;
create policy "room_members: user can update self"
on public.room_members for update to authenticated
using ((select auth.jwt() ->> 'sub') = user_id)
with check ((select auth.jwt() ->> 'sub') = user_id);

drop policy if exists "room_members: host can update" on public.room_members;
create policy "room_members: host can update"
on public.room_members for update to authenticated
using (
  exists (
    select 1 from public.rooms r
    where r.id = room_id
      and r.host_user_id = (select auth.jwt() ->> 'sub')
  )
)
with check (
  exists (
    select 1 from public.rooms r
    where r.id = room_id
      and r.host_user_id = (select auth.jwt() ->> 'sub')
  )
);

drop policy if exists "room_members: user can leave (delete self)" on public.room_members;
create policy "room_members: user can leave (delete self)"
on public.room_members for delete to authenticated
using ((select auth.jwt() ->> 'sub') = user_id);

-- ---------------------------------------------------------------------------
-- MESSAGES
-- Only room members can read/send. Sender must be the authenticated user.
-- ---------------------------------------------------------------------------
drop policy if exists "messages: members can select" on public.messages;
create policy "messages: members can select"
on public.messages for select to authenticated
using (public.is_room_member(room_id));

drop policy if exists "messages: members can insert as self" on public.messages;
create policy "messages: members can insert as self"
on public.messages for insert to authenticated
with check (
  (select auth.jwt() ->> 'sub') = sender_user_id
  and public.is_room_member(room_id)
);

-- No update/delete policies: chat messages are immutable in this phase.

-- ---------------------------------------------------------------------------
-- ROOM QUEUE
-- Only room members can read. Members can add tracks as themselves.
-- (Control rule "host only vs any member" can be tightened in a later phase.)
-- ---------------------------------------------------------------------------
drop policy if exists "room_queue: members can select" on public.room_queue;
create policy "room_queue: members can select"
on public.room_queue for select to authenticated
using (public.is_room_member(room_id));

drop policy if exists "room_queue: members can insert as self" on public.room_queue;
create policy "room_queue: members can insert as self"
on public.room_queue for insert to authenticated
with check (
  (select auth.jwt() ->> 'sub') = added_by_user_id
  and public.is_room_member(room_id)
);

drop policy if exists "room_queue: members can update" on public.room_queue;
create policy "room_queue: members can update"
on public.room_queue for update to authenticated
using (public.is_room_member(room_id))
with check (public.is_room_member(room_id));

drop policy if exists "room_queue: members can delete" on public.room_queue;
create policy "room_queue: members can delete"
on public.room_queue for delete to authenticated
using (public.is_room_member(room_id));

-- ---------------------------------------------------------------------------
-- LISTENING STATE
-- Only room members can read/write. updated_by_user_id must be the current user.
-- (Playback authority rule can be tightened later, e.g. host only.)
-- ---------------------------------------------------------------------------
drop policy if exists "listening_state: members can select" on public.listening_state;
create policy "listening_state: members can select"
on public.listening_state for select to authenticated
using (public.is_room_member(room_id));

drop policy if exists "listening_state: members can insert as self" on public.listening_state;
create policy "listening_state: members can insert as self"
on public.listening_state for insert to authenticated
with check (
  (select auth.jwt() ->> 'sub') = updated_by_user_id
  and public.is_room_member(room_id)
);

drop policy if exists "listening_state: members can update as self" on public.listening_state;
create policy "listening_state: members can update as self"
on public.listening_state for update to authenticated
using (public.is_room_member(room_id))
with check (
  (select auth.jwt() ->> 'sub') = updated_by_user_id
  and public.is_room_member(room_id)
);

-- ---------------------------------------------------------------------------
-- COMPATIBILITY RESULTS
-- Only the two involved users can read/insert/update their result.
-- ---------------------------------------------------------------------------
drop policy if exists "compatibility_results: participants can select" on public.compatibility_results;
create policy "compatibility_results: participants can select"
on public.compatibility_results for select to authenticated
using (
  (select auth.jwt() ->> 'sub') = user_a_id
  or (select auth.jwt() ->> 'sub') = user_b_id
);

drop policy if exists "compatibility_results: participants can insert" on public.compatibility_results;
create policy "compatibility_results: participants can insert"
on public.compatibility_results for insert to authenticated
with check (
  (select auth.jwt() ->> 'sub') = user_a_id
  or (select auth.jwt() ->> 'sub') = user_b_id
);

drop policy if exists "compatibility_results: participants can update" on public.compatibility_results;
create policy "compatibility_results: participants can update"
on public.compatibility_results for update to authenticated
using (
  (select auth.jwt() ->> 'sub') = user_a_id
  or (select auth.jwt() ->> 'sub') = user_b_id
)
with check (
  (select auth.jwt() ->> 'sub') = user_a_id
  or (select auth.jwt() ->> 'sub') = user_b_id
);

-- No delete policy in this phase.
