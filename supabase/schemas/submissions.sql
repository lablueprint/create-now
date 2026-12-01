create table public.submissions (
    id uuid primary key,
    user_id uuid references profiles (id) on delete cascade default auth.uid(),
    prompt_id uuid not null references prompts (id) on delete cascade,
    image_path text unique
)