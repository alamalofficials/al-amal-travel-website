-- ============================================================
-- AL AMAL TRAVEL & TOURISM — Production Supabase Schema
-- Run this in Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================

-- 1. Site Settings (100% Customizable Branding & Contact)
create table if not exists public.site_settings (
  id text primary key default 'main',
  brand_name text not null default 'AL AMAL TRAVEL & TOURISM',
  hero_title text not null default 'Your gateway to the world.',
  hero_subtitle text not null default 'Visas, Umrah, flights, hotels, group tours, airport transfers & car rentals — one clear place to plan and book with Al Amal Travel & Tourism.',
  address text not null default 'Office 42 DB Kud Wala Road, Tahseel Yazman, District Bahawalpur',
  phone_1 text not null default '0346 8841090',
  phone_2 text not null default '0320 1869635',
  email text not null default 'alamal.officials@gmail.com',
  whatsapp_number text not null default '923468841090',
  hours text not null default 'MON to SAT: 10:00 AM – 8:00 PM · SUN & Public Holidays: OFF',
  updated_at timestamptz default now()
);

-- 2. Visas Catalog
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

-- 3. Umrah Packages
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

-- 4. Group & Private Tours
create table if not exists public.tours (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  type text not null,
  country text not null,
  days text not null,
  price integer not null,
  note text,
  created_at timestamptz default now()
);

-- 5. Customer Bookings & Enquiries
create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  ref text unique not null,
  user_id uuid references auth.users(id) on delete set null,
  item text not null,
  customer_name text not null,
  phone text not null,
  city text,
  notes text,
  status text not null default 'Received · Advisor Assigned',
  travel_date text,
  created_at timestamptz default now()
);

-- 6. User Profiles (with role: 'customer' or 'admin')
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  role text not null default 'customer',
  created_at timestamptz default now()
);

-- Enable Row Level Security (RLS)
alter table public.site_settings enable row level security;
alter table public.visas enable row level security;
alter table public.umrah_packages enable row level security;
alter table public.tours enable row level security;
alter table public.bookings enable row level security;
alter table public.profiles enable row level security;

-- Public Read Policies for Catalog & Branding
create policy "Public read site_settings" on public.site_settings for select using (true);
create policy "Public read visas" on public.visas for select using (true);
create policy "Public read umrah_packages" on public.umrah_packages for select using (true);
create policy "Public read tours" on public.tours for select using (true);

-- Anyone can submit an enquiry/booking; users can view their own or lookup by ref
create policy "Anyone can create bookings" on public.bookings for insert with check (true);
create policy "Public read bookings" on public.bookings for select using (true);

-- Admin Write Policies (authenticated admins only)
create or replace function public.is_admin() returns boolean as $$
  select exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  );
$$ language sql security definer;

create policy "Admin update site_settings" on public.site_settings for all using (public.is_admin());
create policy "Admin manage visas" on public.visas for all using (public.is_admin());
create policy "Admin manage umrah" on public.umrah_packages for all using (public.is_admin());
create policy "Admin manage tours" on public.tours for all using (public.is_admin());
create policy "Admin update bookings" on public.bookings for update using (public.is_admin());
create policy "Admin delete bookings" on public.bookings for delete using (public.is_admin());

create policy "Users read own profile" on public.profiles for select using (auth.uid() = id);
create policy "Users insert own profile" on public.profiles for insert with check (auth.uid() = id);

-- Seed default site_settings
insert into public.site_settings (id) values ('main') on conflict (id) do nothing;
