-- All accounts use the password: password123
--
--   artist1@example.com  -> artist, beginner
--   artist2@example.com  -> artist, advanced
--   admin@example.com    -> admin

-- Auth users
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change
)
select
  '00000000-0000-0000-0000-000000000000', u.id, 'authenticated', 'authenticated', u.email,
  extensions.crypt('password123', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}', '{}', now(), now(),
  '', '', '', ''
from (values
  ('11111111-1111-1111-1111-111111111111'::uuid, 'artist1@example.com'),
  ('22222222-2222-2222-2222-222222222222'::uuid, 'artist2@example.com'),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'::uuid, 'admin@example.com')
) as u(id, email);

insert into auth.identities (
  id, user_id, provider_id, provider, identity_data, last_sign_in_at, created_at, updated_at
)
select
  gen_random_uuid(), u.id, u.id::text, 'email',
  jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
  now(), now(), now()
from auth.users u
where u.email like '%@example.com';

-- Profiles
insert into public.profiles (id, username, birth_date, state, track, role) values
  ('11111111-1111-1111-1111-111111111111', 'sunny_sketches', '2012-04-15', 'CA', 'beginner', 'artist'),
  ('22222222-2222-2222-2222-222222222222', 'inkwell_ivy',    '2009-09-02', 'NY', 'advanced', 'artist'),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'createnow_staff','1995-01-20', 'CA', 'advanced', 'admin');

-- Submissions
insert into public.submissions (id, user_id, prompt_id, image_path, visibility, moderation_status) values
  ('11111111-1111-1111-1111-111111111112', '22222222-2222-2222-2222-222222222222', '22222222-2222-2222-2222-222222222222/11111111-1111-1111-1111-111111111112.jpg', 'community', 'approved')
  ('11111111-1111-1111-1111-111111111113', '22222222-2222-2222-2222-222222222223', '22222222-2222-2222-2222-222222222223/11111111-1111-1111-1111-111111111113.jpg', 'community', 'approved')
  ('11111111-1111-1111-1111-111111111114', '22222222-2222-2222-2222-222222222224', '22222222-2222-2222-2222-222222222224/11111111-1111-1111-1111-111111111114.jpg', 'private', 'approved')
  ('11111111-1111-1111-1111-111111111115', '22222222-2222-2222-2222-222222222225', '22222222-2222-2222-2222-222222222225/11111111-1111-1111-1111-111111111115.jpg', 'community', 'removed')
  ('11111111-1111-1111-1111-111111111116', '22222222-2222-2222-2222-222222222226', '22222222-2222-2222-2222-222222222226/11111111-1111-1111-1111-111111111116.jpg', 'community', 'pending')
  ('11111111-1111-1111-1111-111111111117', '22222222-2222-2222-2222-222222222227', '22222222-2222-2222-2222-222222222227/11111111-1111-1111-1111-111111111117.jpg', 'community', 'approved')
  ('11111111-1111-1111-1111-111111111118', '22222222-2222-2222-2222-222222222228', '22222222-2222-2222-2222-222222222228/11111111-1111-1111-1111-111111111118.jpg', 'community', 'approved')
  
