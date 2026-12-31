-- Run once in Supabase > SQL Editor
-- The agent's memory: one row per job it has already processed

create table if not exists public.jobs (
  id           bigserial primary key,
  job_url      text unique not null,   -- the job's stable key, e.g. adzuna-1234567890
  job_title    text,
  company      text,
  processed_at timestamptz default now()
);

-- Keep the table private. n8n connects with the service_role key, which bypasses row level security
alter table public.jobs enable row level security;

-- Newer Supabase projects do not grant access by default
grant usage on schema public to service_role;
grant select, insert, update, delete on table public.jobs to service_role;
grant usage, select on sequence public.jobs_id_seq to service_role;
