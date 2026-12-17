-- Run once in the Supabase SQL Editor.
-- Keeps a single heartbeat row and retains only the latest week's job history.

create extension if not exists pg_cron;

create table if not exists public.project_heartbeat (
  id smallint primary key check (id = 1),
  updated_at timestamptz not null default now(),
  update_count bigint not null default 0
);

alter table public.project_heartbeat enable row level security;
revoke all on public.project_heartbeat from public, anon, authenticated;

insert into public.project_heartbeat (id)
values (1)
on conflict (id) do nothing;

select cron.unschedule(jobid)
from cron.job
where jobname = 'pro-fitness-daily-heartbeat';

select cron.schedule(
  'pro-fitness-daily-heartbeat',
  '15 0 * * *',
  $job$
    insert into public.project_heartbeat (id, updated_at, update_count)
    values (1, now(), 1)
    on conflict (id) do update
      set updated_at = now(),
          update_count = public.project_heartbeat.update_count + 1;

    delete from cron.job_run_details
    where jobid = (
      select jobid
      from cron.job
      where jobname = 'pro-fitness-daily-heartbeat'
    )
      and end_time < now() - interval '7 days';
  $job$
);
