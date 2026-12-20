-- ============================================================================
-- AST NETWORK V3.3 - Supabase Schema & Row Level Security (RLS)
-- Paste and run this once inside: Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================================

-- 1. User Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  wallet_address text,
  preferred_lang text default 'ar' check (preferred_lang in ('ar', 'en')),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.profiles enable row level security;

create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

-- Auto-create profile row when a new user signs up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 2. Synced Favorites Watchlist
create table if not exists public.user_favorites (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  symbol text not null,
  created_at timestamptz default now(),
  unique (user_id, symbol)
);

alter table public.user_favorites enable row level security;

create policy "Users can view own favorites"
  on public.user_favorites for select
  using (auth.uid() = user_id);

create policy "Users can insert own favorites"
  on public.user_favorites for insert
  with check (auth.uid() = user_id);

create policy "Users can delete own favorites"
  on public.user_favorites for delete
  using (auth.uid() = user_id);

-- 3. Price Alerts
create table if not exists public.price_alerts (
  id bigserial primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  symbol text not null,
  target_price numeric not null check (target_price > 0),
  direction text not null check (direction in ('above', 'below')),
  active boolean default true,
  created_at timestamptz default now()
);

alter table public.price_alerts enable row level security;

create policy "Users can manage own price alerts"
  on public.price_alerts for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
