-- Дополнительные таблицы VideoTube: Shorts, плейлисты, элементы плейлистов и метаданные эфиров.
-- Выполнять один раз в Supabase SQL Editor. Существующие таблицы не удаляются.

alter table public.videos add column if not exists video_type text not null default 'video'
  check (video_type in ('video','short','live_replay'));
alter table public.videos add column if not exists duration_seconds integer;
alter table public.videos add column if not exists is_live boolean not null default false;

create table if not exists public.playlists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text default '',
  visibility text not null default 'public' check (visibility in ('public','unlisted','private')),
  created_at timestamptz not null default now()
);
create table if not exists public.playlist_videos (
  playlist_id uuid not null references public.playlists(id) on delete cascade,
  video_id uuid not null references public.videos(id) on delete cascade,
  added_at timestamptz not null default now(),
  position integer not null default 0,
  primary key (playlist_id, video_id)
);
create table if not exists public.live_streams (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text default '',
  status text not null default 'scheduled' check (status in ('scheduled','live','ended')),
  playback_url text,
  provider_stream_id text,
  scheduled_at timestamptz,
  started_at timestamptz,
  ended_at timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists public.video_settings (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  theme text not null default 'light' check (theme in ('light','dark','system')),
  autoplay boolean not null default true,
  notifications_enabled boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.playlists enable row level security;
alter table public.playlist_videos enable row level security;
alter table public.live_streams enable row level security;
alter table public.video_settings enable row level security;

drop policy if exists "Read visible playlists" on public.playlists;
create policy "Read visible playlists" on public.playlists for select to anon, authenticated
using (visibility='public' or user_id=auth.uid());
drop policy if exists "Manage own playlists" on public.playlists;
create policy "Manage own playlists" on public.playlists for all to authenticated
using (user_id=auth.uid()) with check (user_id=auth.uid());
drop policy if exists "Read playlist videos" on public.playlist_videos;
create policy "Read playlist videos" on public.playlist_videos for select to anon, authenticated
using (exists(select 1 from public.playlists p where p.id=playlist_id and (p.visibility='public' or p.user_id=auth.uid())));
drop policy if exists "Manage items in own playlists" on public.playlist_videos;
create policy "Manage items in own playlists" on public.playlist_videos for all to authenticated
using (exists(select 1 from public.playlists p where p.id=playlist_id and p.user_id=auth.uid()))
with check (exists(select 1 from public.playlists p where p.id=playlist_id and p.user_id=auth.uid()));
drop policy if exists "Read live streams" on public.live_streams;
create policy "Read live streams" on public.live_streams for select to anon, authenticated
using (status='live' or user_id=auth.uid());
drop policy if exists "Manage own live streams" on public.live_streams;
create policy "Manage own live streams" on public.live_streams for all to authenticated
using (user_id=auth.uid()) with check (user_id=auth.uid());
drop policy if exists "Read own video settings" on public.video_settings;
create policy "Read own video settings" on public.video_settings for select to authenticated using (user_id=auth.uid());
drop policy if exists "Manage own video settings" on public.video_settings;
create policy "Manage own video settings" on public.video_settings for all to authenticated
using (user_id=auth.uid()) with check (user_id=auth.uid());

create index if not exists videos_type_created_idx on public.videos(video_type, created_at desc);
create index if not exists live_streams_status_idx on public.live_streams(status, scheduled_at);
