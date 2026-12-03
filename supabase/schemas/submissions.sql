create table public.submissions (
    id uuid primary key,
    user_id uuid references profiles (id) on delete cascade default auth.uid(),
    prompt_id uuid not null references prompts (id) on delete cascade,
    image_path text unique check (image_path ~ ('^' || user_id::text || '/[1-9][0-9]*\.jpg$')),
    visibility public.submission_visibility default 'private',
    moderation_status public.moderation_status default 'pending',
    created_at  timestamptz not null default now()
)

-- Grants
grant select on public.submissions to authenticated;
grant insert (id, prompt_id, image_path, visibility) on public.submissions to authenticated;
grant update (visibility) on public.submissions to authenticated;
grant update (moderation_status) on public.submissions to service_role

-- Row Level Security
alter table public.submissions enable row level security;

create policy "Users can read their own profile"
  on public.submissions for select
  to authenticated
  using (id = (select auth.uid()));

create policy "Signed-in users can see other users' submissions"
    on public.submissions for select
    to authenticated
    using (
        visibility = 'community',
        moderation_status = 'approved'
    );

create policy "Admin can see all submissions"
  on public.submissions for select
  to authenticated
  using (
        exists (
            select 1
            from public.submissions
            where profiles.id = (select auth.uid())
                and profiles.role = 'admin'
        )
    );

create policy "Users can create their own submissions"
  on public.submissions for insert
  to authenticated
  with check (
    (select auth.uid()) = user_id
    and moderation_status = 'pending'
    and timestamptz = now
    );

create policy "Users can create their own submissions"
  on public.submissions for insert
  to authenticated
  with check (user_id = (select auth.uid()));

create policy "Users can edit their own submissions"
  on public.submissions for update
  to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Users can delete their own profile."
  on public.submissions for delete
  to authenticated
  using ( (select auth.uid()) = user_id );

-- Functions

-- admin-only function that can update moderation_status
create function set_moderation_status(
  submission_id bigint,
  new_status public.moderation_status,
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'only admins can moderate submissions' using errcode = '42501';
  end if;

  update public.submissions
  set moderation_status = new_status
  where id = submission_id;
end;
$$;