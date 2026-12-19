-- Music Co - initial schema
-- Phase 4: database schema for the first end-to-end journey.
--
-- Notes:
-- - Clerk user IDs are stored as TEXT (JWT subject / auth.jwt()->>'sub').
-- - Internal record IDs use UUID.
-- - Timestamps are UTC (timestamptz).
-- - RLS policies are added in Phase 5 (this migration defines structure only).

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- Profiles
-- One row per Clerk user. `id` is the Clerk user ID (JWT sub).
-- ---------------------------------------------------------------------------
create table if not exists public.profiles (
  id text primary key,
  email text,
  display_name text,
  username text,
  avatar_path text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  constraint profiles_username_length_check
    check (username is null or char_length(username) between 3 and 30),
  constraint profiles_display_name_length_check
    check (display_name is null or char_length(display_name) <= 80)
);

create unique index if not exists profiles_username_unique_idx
  on public.profiles (lower(username))
  where username is not null;

comment on table public.profiles is 'One profile per Clerk user. id = Clerk JWT subject (sub).';
comment on column public.profiles.id is 'Clerk user ID (text).';

-- ---------------------------------------------------------------------------
-- Rooms
-- A listening room hosted by a Clerk user.
-- ---------------------------------------------------------------------------
create table if not exists public.rooms (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  host_user_id text not null references public.profiles (id) on delete restrict,
  name text,
  status text not null default 'waiting',
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  ended_at timestamptz,
  constraint rooms_code_unique unique (code),
  constraint rooms_status_check
    check (status in ('waiting', 'active', 'ended')),
  constraint rooms_code_length_check
    check (char_length(code) between 4 and 16),
  constraint rooms_name_length_check
    check (name is null or char_length(name) <= 80),
  constraint rooms_ended_at_check
    check ((status = 'ended' and ended_at is not null) or (status <> 'ended'))
);

create index if not exists rooms_host_user_id_idx on public.rooms (host_user_id);
create index if not exists rooms_status_idx on public.rooms (status);
create index if not exists rooms_created_at_idx on public.rooms (created_at desc);

comment on table public.rooms is 'Shared listening rooms. code is the join code shown to users.';

-- ---------------------------------------------------------------------------
-- Room members
-- Tracks who is/was in a room. A user may only have one active membership
-- (left_at is null) per room.
-- ---------------------------------------------------------------------------
create table if not exists public.room_members (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms (id) on delete cascade,
  user_id text not null references public.profiles (id) on delete cascade,
  role text not null default 'member',
  joined_at timestamptz not null default timezone('utc', now()),
  left_at timestamptz,
  constraint room_members_role_check
    check (role in ('host', 'member')),
  constraint room_members_left_after_join_check
    check (left_at is null or left_at >= joined_at)
);

create unique index if not exists room_members_one_active_membership_idx
  on public.room_members (room_id, user_id)
  where left_at is null;

create index if not exists room_members_room_id_idx on public.room_members (room_id);
create index if not exists room_members_user_id_idx on public.room_members (user_id);
create index if not exists room_members_room_joined_at_idx
  on public.room_members (room_id, joined_at desc);

comment on table public.room_members is 'Room membership history; active membership has left_at null.';

-- ---------------------------------------------------------------------------
-- Room queue
-- Tracks queued for playback in a room.
-- ---------------------------------------------------------------------------
create table if not exists public.room_queue (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms (id) on delete cascade,
  added_by_user_id text not null references public.profiles (id) on delete restrict,
  provider text not null default 'unknown',
  provider_track_id text not null,
  title text not null,
  artist text,
  artwork_url text,
  duration_ms integer,
  position integer not null default 0,
  added_at timestamptz not null default timezone('utc', now()),
  constraint room_queue_duration_check
    check (duration_ms is null or duration_ms >= 0),
  constraint room_queue_position_check
    check (position >= 0),
  constraint room_queue_title_length_check
    check (char_length(title) > 0 and char_length(title) <= 300)
);

create index if not exists room_queue_room_position_idx
  on public.room_queue (room_id, position asc, added_at asc);
create index if not exists room_queue_room_id_idx on public.room_queue (room_id);
create index if not exists room_queue_added_by_user_id_idx
  on public.room_queue (added_by_user_id);

comment on table public.room_queue is 'Ordered queue of tracks for a room.';

-- ---------------------------------------------------------------------------
-- Messages
-- Chat messages scoped to a room.
-- ---------------------------------------------------------------------------
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms (id) on delete cascade,
  sender_user_id text not null references public.profiles (id) on delete restrict,
  message_text text not null,
  created_at timestamptz not null default timezone('utc', now()),
  constraint messages_text_length_check
    check (char_length(trim(message_text)) > 0 and char_length(message_text) <= 1000)
);

create index if not exists messages_room_created_at_idx
  on public.messages (room_id, created_at desc);
create index if not exists messages_sender_user_id_idx
  on public.messages (sender_user_id);

comment on table public.messages is 'Room chat messages. sender_user_id must match authenticated Clerk subject (enforced in Phase 5 RLS).';

-- ---------------------------------------------------------------------------
-- Listening state
-- Current shared playback state for a room (one row per room).
-- ---------------------------------------------------------------------------
create table if not exists public.listening_state (
  room_id uuid primary key references public.rooms (id) on delete cascade,
  current_queue_item_id uuid references public.room_queue (id) on delete set null,
  current_track_id text,
  position_ms integer not null default 0,
  is_playing boolean not null default false,
  updated_by_user_id text not null references public.profiles (id) on delete restrict,
  updated_at timestamptz not null default timezone('utc', now()),
  constraint listening_state_position_check
    check (position_ms >= 0)
);

create index if not exists listening_state_updated_at_idx
  on public.listening_state (updated_at desc);

comment on table public.listening_state is 'Shared playback state per room; one row per room.';

-- ---------------------------------------------------------------------------
-- Compatibility results (optional / extend later)
-- Stored compatibility score between two users.
-- ---------------------------------------------------------------------------
create table if not exists public.compatibility_results (
  id uuid primary key default gen_random_uuid(),
  user_a_id text not null references public.profiles (id) on delete cascade,
  user_b_id text not null references public.profiles (id) on delete cascade,
  score numeric(5,2) not null,
  shared_genres jsonb not null default '[]'::jsonb,
  details jsonb not null default '{}'::jsonb,
  calculated_at timestamptz not null default timezone('utc', now()),
  constraint compatibility_results_score_check
    check (score >= 0 and score <= 100),
  constraint compatibility_results_distinct_users_check
    check (user_a_id <> user_b_id),
  constraint compatibility_results_user_order_check
    check (user_a_id < user_b_id)
);

create unique index if not exists compatibility_results_pair_unique_idx
  on public.compatibility_results (user_a_id, user_b_id);

create index if not exists compatibility_results_user_a_idx
  on public.compatibility_results (user_a_id);
create index if not exists compatibility_results_user_b_idx
  on public.compatibility_results (user_b_id);
create index if not exists compatibility_results_calculated_at_idx
  on public.compatibility_results (calculated_at desc);

comment on table public.compatibility_results is 'Optional stored compatibility score between two users. user_a_id < user_b_id enforces canonical pair ordering.';
