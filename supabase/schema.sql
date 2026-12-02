-- BK Engineering portfolio schema
-- Run this in Supabase SQL Editor after creating your Supabase project.
-- Replace the UUID below with your own Auth user ID before running.

create extension if not exists pgcrypto;

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null,
  description text not null,
  image_url text,
  model_url text,
  files jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.project_parts (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  name text not null,
  part_number text,
  material text,
  description text,
  created_at timestamptz not null default now()
);

alter table public.projects enable row level security;
alter table public.project_parts enable row level security;

-- Public visitors can read published project cards and part descriptions.
drop policy if exists "Public can read projects" on public.projects;
create policy "Public can read projects"
on public.projects for select using (true);

drop policy if exists "Public can read project parts" on public.project_parts;
create policy "Public can read project parts"
on public.project_parts for select using (true);

-- IMPORTANT: administrator-only policies are tied to the specific Auth user UUID.
-- Replace f72ade7f-41f0-4428-a038-1f054971f110 in both policies with your own Supabase Auth UID.
drop policy if exists "Admin manages projects" on public.projects;
create policy "Admin manages projects"
on public.projects for all
using (auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid)
with check (auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid);

drop policy if exists "Admin manages project parts" on public.project_parts;
create policy "Admin manages project parts"
on public.project_parts for all
using (auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid)
with check (auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid);

-- Private storage bucket for original CAD files; uploaded assets can be signed/downloaded
-- only by the admin policy below. Public image delivery can instead use a separate public bucket.
insert into storage.buckets (id, name, public, file_size_limit)
values ('portfolio', 'portfolio', false, 524288000)
on conflict (id) do update set public = false, file_size_limit = 524288000;

drop policy if exists "Admin uploads portfolio files" on storage.objects;
create policy "Admin uploads portfolio files"
on storage.objects for insert
with check (bucket_id = 'portfolio' and auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid);

drop policy if exists "Admin reads portfolio files" on storage.objects;
create policy "Admin reads portfolio files"
on storage.objects for select
using (bucket_id = 'portfolio' and auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid);

drop policy if exists "Admin updates portfolio files" on storage.objects;
create policy "Admin updates portfolio files"
on storage.objects for update
using (bucket_id = 'portfolio' and auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid)
with check (bucket_id = 'portfolio' and auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid);

drop policy if exists "Admin deletes portfolio files" on storage.objects;
create policy "Admin deletes portfolio files"
on storage.objects for delete
using (bucket_id = 'portfolio' and auth.uid() = 'f72ade7f-41f0-4428-a038-1f054971f110'::uuid);
