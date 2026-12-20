-- Music Co - Phase 7: enable Realtime for room tables
-- Postgres Changes only emit events for tables in the supabase_realtime publication.
-- Run this in the DEV Supabase project after 001 and 002.
--
-- Idempotent: safe to run more than once.

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'messages'
  ) then
    alter publication supabase_realtime add table public.messages;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'room_queue'
  ) then
    alter publication supabase_realtime add table public.room_queue;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'listening_state'
  ) then
    alter publication supabase_realtime add table public.listening_state;
  end if;
end $$;

-- Note: RLS from 002_rls_policies.sql still applies to Realtime events.
-- Only active room members can receive these changes (is_room_member()).
