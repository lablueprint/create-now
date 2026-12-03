-- pgTAP tests for public.activities

begin;
create extension if not exists pgtap with schema extensions;

select plan(6);

insert into auth.users (id, email) values
  ('a0000000-0000-0000-0000-000000000001', 'activity_artist_a@test.local'),
  ('b0000000-0000-0000-0000-000000000001', 'activity_artist_b@test.local');

insert into public.profiles (id, username, birth_date, state, track, role) values
  ('a0000000-0000-0000-0000-000000000001', 'activity_artist_a', '2012-01-01', 'CA', 'beginner', 'artist'),
  ('b0000000-0000-0000-0000-000000000001', 'activity_artist_b', '2011-06-15', 'NY', 'advanced', 'artist');

insert into public.activities (user_id, day, kind) values
  ('a0000000-0000-0000-0000-000000000001', '2024-06-01', 'upload'),
  ('b0000000-0000-0000-0000-000000000001', '2024-06-02', 'daily_prompt');

select has_table('public', 'activities', 'activities table exists');
select is(
  (select relrowsecurity from pg_class where oid = 'public.activities'::regclass),
  true,
  'RLS is enabled on activities'
);

set local role authenticated;
select set_config(
  'request.jwt.claims',
  '{"sub":"a0000000-0000-0000-0000-000000000001","role":"authenticated"}',
  true
);

select results_eq(
  $$ select user_id::text from public.activities $$,
  $$ values ('a0000000-0000-0000-0000-000000000001') $$,
  'users can only see their own activity'
);

select throws_ok(
  $$ insert into public.activities (user_id, day, kind)
     values ('a0000000-0000-0000-0000-000000000001', '2024-06-03', 'upload') $$,
  '42501',
  null,
  'users cannot insert activity'
);

select is_empty(
  $$ update public.activities
     set kind = 'daily_prompt'
     where user_id = 'a0000000-0000-0000-0000-000000000001'
     returning user_id $$,
  'users cannot update activity'
);

select is_empty(
  $$ delete from public.activities
     where user_id = 'a0000000-0000-0000-0000-000000000001'
     returning user_id $$,
  'users cannot delete activity'
);

select * from finish();
rollback;