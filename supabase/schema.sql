-- Independent backend for موكب الشهيد محمد العسكري.
-- Run in a NEW Supabase project dedicated to this app.
-- Never put the service_role key in the mobile app or admin browser.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  role text not null default 'viewer' check (role in ('admin', 'editor', 'viewer')),
  created_at timestamptz not null default now()
);

create table if not exists public.news (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null default '',
  cover_path text,
  published boolean not null default false,
  published_at timestamptz,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.majalis (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  event_date timestamptz,
  location text not null default '',
  cover_path text,
  category text not null default 'general',
  published boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.media_items (
  id uuid primary key default gen_random_uuid(),
  title text not null default '',
  description text not null default '',
  file_path text not null,
  media_type text not null check (media_type in ('image', 'video', 'audio')),
  album text not null default 'الصور الميدانية',
  published boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.library_items (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  file_path text not null,
  file_type text not null default 'document',
  published boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.procession_sections (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  sort_order integer not null default 0,
  is_visible boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists news_published_idx on public.news (published, published_at desc);
create index if not exists majalis_published_idx on public.majalis (published, event_date desc);
create index if not exists media_published_idx on public.media_items (published, created_at desc);
create index if not exists library_published_idx on public.library_items (published, created_at desc);
create index if not exists procession_sections_order_idx on public.procession_sections (sort_order);

create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid()
$$;

alter table public.profiles enable row level security;
alter table public.news enable row level security;
alter table public.majalis enable row level security;
alter table public.media_items enable row level security;
alter table public.library_items enable row level security;
alter table public.procession_sections enable row level security;

-- A user can read only their own profile. Role assignment is performed by the project owner.
create policy "read own profile" on public.profiles
for select to authenticated using (id = auth.uid());

create policy "admins manage profiles" on public.profiles
for all to authenticated
using (public.current_user_role() = 'admin')
with check (public.current_user_role() = 'admin');

create policy "public reads published news" on public.news
for select to anon, authenticated using (published = true);

create policy "staff reads all news" on public.news
for select to authenticated
using (public.current_user_role() in ('admin', 'editor'));

create policy "staff manages news" on public.news
for all to authenticated
using (public.current_user_role() in ('admin', 'editor'))
with check (public.current_user_role() in ('admin', 'editor'));

create policy "public reads published majalis" on public.majalis
for select to anon, authenticated using (published = true);

create policy "staff reads all majalis" on public.majalis
for select to authenticated
using (public.current_user_role() in ('admin', 'editor'));

create policy "staff manages majalis" on public.majalis
for all to authenticated
using (public.current_user_role() in ('admin', 'editor'))
with check (public.current_user_role() in ('admin', 'editor'));

create policy "public reads published media" on public.media_items
for select to anon, authenticated using (published = true);

create policy "staff reads all media" on public.media_items
for select to authenticated
using (public.current_user_role() in ('admin', 'editor'));

create policy "staff manages media" on public.media_items
for all to authenticated
using (public.current_user_role() in ('admin', 'editor'))
with check (public.current_user_role() in ('admin', 'editor'));

create policy "public reads published library" on public.library_items
for select to anon, authenticated using (published = true);

create policy "staff reads all library" on public.library_items
for select to authenticated
using (public.current_user_role() in ('admin', 'editor'));

create policy "staff manages library" on public.library_items
for all to authenticated
using (public.current_user_role() in ('admin', 'editor'))
with check (public.current_user_role() in ('admin', 'editor'));

create policy "public reads visible sections" on public.procession_sections
for select to anon, authenticated using (is_visible = true);

create policy "admins manage sections" on public.procession_sections
for all to authenticated
using (public.current_user_role() = 'admin')
with check (public.current_user_role() = 'admin');

-- Create a private bucket for uploaded content. Publicly displayed files should be
-- served through signed URLs or a separately configured public bucket as appropriate.
insert into storage.buckets (id, name, public)
values ('procession-media', 'procession-media', true)
on conflict (id) do update set public = true;

create policy "staff upload procession media" on storage.objects
for insert to authenticated
with check (
  bucket_id = 'procession-media'
  and public.current_user_role() in ('admin', 'editor')
);

create policy "staff read procession media" on storage.objects
for select to authenticated
using (
  bucket_id = 'procession-media'
  and public.current_user_role() in ('admin', 'editor')
);

create policy "staff update procession media" on storage.objects
for update to authenticated
using (
  bucket_id = 'procession-media'
  and public.current_user_role() in ('admin', 'editor')
)
with check (
  bucket_id = 'procession-media'
  and public.current_user_role() in ('admin', 'editor')
);

create policy "admins delete procession media" on storage.objects
for delete to authenticated
using (
  bucket_id = 'procession-media'
  and public.current_user_role() = 'admin'
);
