create table public.activities (
    user_id uuid not null references public.profiles (id) on delete cascade,
    day date not null check (day > '1900-01-01' and day <= public.app_today()),
    kind public.activity_kind not null,
    created_at timestamptz not null default now(),
    primary key (user_id, day)
);

-- Grants
grant select, update, delete on public.activities to authenticated;
grant all on public.activities to service_role;

-- Row Level Security
alter table public.activities enable row level security;

create policy "Users can read their own activties"
  on public.activities for select
  to authenticated
  using (user_id = (select auth.uid()));

create policy "Admins can see all activity"
  on public.activities for select
  to authenticated
  using ((select public.is_admin()));

create policy "Table can only be written by service code"
  on public.activities for all
  to authenticated
  using (false)
  with check (false);
