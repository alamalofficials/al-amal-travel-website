-- ============================================================
-- AL AMAL TRAVEL & TOURISM v2 — Complete Production Schema
-- Run in Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================

create table if not exists public.site_settings (
  id text primary key default 'main',
  brand_name text not null default 'AL AMAL TRAVEL & TOURISM',
  hero_title text not null default 'Your gateway to the world.',
  hero_subtitle text not null default 'Visas, Umrah, flights, hotels, group tours, and airport transfers — one clear place to plan and book with Al Amal Travel & Tourism.',
  hero_image text default './images/hero.jpg',
  logo_image text default './images/logo.png',
  address text not null default 'Office 42 DB Kud Wala Road, Tahseel Yazman, District Bahawalpur',
  phone_1 text not null default '0346 8841090',
  phone_2 text not null default '0320 1869635',
  email text not null default 'Support@alamaltravel.com',
  whatsapp_number text not null default '923468841090',
  hours text not null default 'MON to SAT: 10:00 AM – 8:00 PM · SUN & Public Holidays: OFF',
  updated_at timestamptz default now()
);

create table if not exists public.visas (
  id uuid primary key default gen_random_uuid(),
  country text not null,
  region text not null,
  price integer not null default 0,
  processing_time text not null,
  validity text not null,
  docs jsonb not null default '[]'::jsonb,
  created_at timestamptz default now()
);

create table if not exists public.umrah_packages (
  id text primary key,
  title text not null,
  badge text not null,
  flight text not null,
  child_price integer not null,
  infant_price integer not null,
  hotels jsonb not null default '[]'::jsonb,
  created_at timestamptz default now()
);

create table if not exists public.tours (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  type text not null,
  country text not null,
  days text not null,
  price integer not null,
  image_url text default './images/istanbul.jpg',
  note text,
  created_at timestamptz default now()
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  ref text unique not null,
  user_id uuid references auth.users(id) on delete set null,
  item text not null,
  customer_name text not null,
  phone text not null,
  email text,
  city text,
  notes text,
  admin_notes text,
  status text not null default 'Received · Advisor Assigned',
  travel_date text,
  created_at timestamptz default now()
);

create table if not exists public.promotions (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text,
  discount_label text not null,
  promo_code text,
  image_url text default './images/dubai.jpg',
  target_section text default '#tours',
  expires_at timestamptz not null,
  is_active boolean not null default true,
  created_at timestamptz default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  message text not null,
  link_url text default '#offers',
  created_at timestamptz default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  phone text,
  role text not null default 'customer',
  created_at timestamptz default now()
);

-- Enable RLS
alter table public.site_settings enable row level security;
alter table public.visas enable row level security;
alter table public.umrah_packages enable row level security;
alter table public.tours enable row level security;
alter table public.bookings enable row level security;
alter table public.promotions enable row level security;
alter table public.notifications enable row level security;
alter table public.profiles enable row level security;

create or replace function public.is_admin() returns boolean as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$ language sql security definer;

-- Public Read (drop-if-exists so the script can be re-run safely)
drop policy if exists "Public read site_settings" on public.site_settings;
drop policy if exists "Public read visas" on public.visas;
drop policy if exists "Public read umrah_packages" on public.umrah_packages;
drop policy if exists "Public read tours" on public.tours;
drop policy if exists "Public read promotions" on public.promotions;
drop policy if exists "Public read notifications" on public.notifications;
create policy "Public read site_settings" on public.site_settings for select using (true);
create policy "Public read visas" on public.visas for select using (true);
create policy "Public read umrah_packages" on public.umrah_packages for select using (true);
create policy "Public read tours" on public.tours for select using (true);
create policy "Public read promotions" on public.promotions for select using (true);
create policy "Public read notifications" on public.notifications for select using (true);

-- Bookings
drop policy if exists "Anyone create bookings" on public.bookings;
drop policy if exists "Public read bookings" on public.bookings;
drop policy if exists "Admin update bookings" on public.bookings;
drop policy if exists "Admin delete bookings" on public.bookings;
create policy "Anyone create bookings" on public.bookings for insert with check (true);
create policy "Public read bookings" on public.bookings for select using (true);
create policy "Admin update bookings" on public.bookings for update using (public.is_admin());
create policy "Admin delete bookings" on public.bookings for delete using (public.is_admin());

-- Admin Full CRUD
drop policy if exists "Admin manage site_settings" on public.site_settings;
drop policy if exists "Admin manage visas" on public.visas;
drop policy if exists "Admin manage umrah" on public.umrah_packages;
drop policy if exists "Admin manage tours" on public.tours;
drop policy if exists "Admin manage promotions" on public.promotions;
drop policy if exists "Admin manage notifications" on public.notifications;
create policy "Admin manage site_settings" on public.site_settings for all using (public.is_admin());
create policy "Admin manage visas" on public.visas for all using (public.is_admin());
create policy "Admin manage umrah" on public.umrah_packages for all using (public.is_admin());
create policy "Admin manage tours" on public.tours for all using (public.is_admin());
create policy "Admin manage promotions" on public.promotions for all using (public.is_admin());
create policy "Admin manage notifications" on public.notifications for all using (public.is_admin());

-- Profiles
drop policy if exists "Users read own or admin all profiles" on public.profiles;
drop policy if exists "Users insert own profile" on public.profiles;
drop policy if exists "Admin update profiles" on public.profiles;
create policy "Users read own or admin all profiles" on public.profiles for select using (auth.uid() = id or public.is_admin());
create policy "Users insert own profile" on public.profiles for insert with check (auth.uid() = id);
create policy "Admin update profiles" on public.profiles for update using (public.is_admin());

-- Storage Bucket for Admin Image Uploads
insert into storage.buckets (id, name, public) values ('site-media', 'site-media', true) on conflict (id) do nothing;
drop policy if exists "Public read site-media" on storage.objects;
drop policy if exists "Admin upload site-media" on storage.objects;
drop policy if exists "Admin delete site-media" on storage.objects;
create policy "Public read site-media" on storage.objects for select using (bucket_id = 'site-media');
create policy "Admin upload site-media" on storage.objects for insert with check (bucket_id = 'site-media' and public.is_admin());
create policy "Admin delete site-media" on storage.objects for delete using (bucket_id = 'site-media' and public.is_admin());

-- Realtime for instant push notifications (idempotent)
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end
$$;

insert into public.site_settings (id) values ('main') on conflict (id) do nothing;

-- 100% Website Customization columns on site_settings
alter table public.site_settings add column if not exists testimonials jsonb default '[]'::jsonb;
alter table public.site_settings add column if not exists spotlights jsonb default '[]'::jsonb;

-- Auto-create profile row on every user signup + backfill existing auth.users
create or replace function public.handle_new_user() returns trigger as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)), new.email, 'customer')
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

insert into public.profiles (id, full_name, email, role)
select id, coalesce(raw_user_meta_data->>'full_name', split_part(email, '@', 1)), email, 'customer'
from auth.users
on conflict (id) do nothing;
