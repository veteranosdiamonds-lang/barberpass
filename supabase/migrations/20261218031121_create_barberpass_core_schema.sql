-- Core BarberPass schema. Reconstructed from the live schema and policy catalog.
-- Keep this migration before the access-control and booking-hardening migrations.

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.barbershops (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete restrict,
  name text not null,
  description text,
  address text,
  city text,
  country text not null default 'Venezuela',
  latitude double precision,
  longitude double precision,
  phone text,
  image_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint barbershops_name_check
    check (length(trim(name)) >= 2 and length(trim(name)) <= 100),
  constraint barbershops_latitude_check
    check (latitude is null or (latitude >= -90 and latitude <= 90)),
  constraint barbershops_longitude_check
    check (longitude is null or (longitude >= -180 and longitude <= 180))
);

create table public.barbers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete restrict,
  shop_id uuid references public.barbershops(id) on delete set null,
  display_name text not null,
  bio text,
  avatar_url text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint barbers_display_name_check
    check (length(trim(display_name)) >= 2 and length(trim(display_name)) <= 100)
);

create table public.barber_services (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.barbershops(id) on delete cascade,
  barber_id uuid references public.barbers(id) on delete set null,
  name text not null,
  description text,
  price numeric(12,2) not null,
  currency text not null default 'USD',
  duration_minutes integer not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint barber_services_name_check
    check (length(trim(name)) >= 2 and length(trim(name)) <= 100),
  constraint barber_services_price_check check (price >= 0),
  constraint barber_services_currency_check check (currency in ('USD', 'VES')),
  constraint barber_services_duration_minutes_check
    check (duration_minutes >= 5 and duration_minutes <= 480)
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references auth.users(id) on delete restrict,
  shop_id uuid not null references public.barbershops(id) on delete restrict,
  barber_id uuid not null references public.barbers(id) on delete restrict,
  service_id uuid not null references public.barber_services(id) on delete restrict,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status text not null default 'pending',
  price_at_booking numeric(12,2) not null,
  currency text not null,
  created_at timestamptz not null default now(),
  constraint bookings_time_order check (ends_at > starts_at),
  constraint bookings_status_check
    check (status in ('pending', 'confirmed', 'cancelled', 'completed')),
  constraint bookings_price_at_booking_check check (price_at_booking >= 0),
  constraint bookings_currency_check check (currency in ('USD', 'VES'))
);

create index barbershops_owner_id_idx on public.barbershops(owner_id);
create index barbers_shop_id_idx on public.barbers(shop_id);
create index barbers_shop_active_idx on public.barbers(shop_id, is_active);
create index services_barber_id_idx on public.barber_services(barber_id);
create index services_shop_active_idx on public.barber_services(shop_id, is_active);
create index bookings_barber_start_idx on public.bookings(barber_id, starts_at);
create index bookings_customer_start_idx on public.bookings(customer_id, starts_at desc);

alter table public.profiles enable row level security;
alter table public.barbershops enable row level security;
alter table public.barbers enable row level security;
alter table public.barber_services enable row level security;
alter table public.bookings enable row level security;

create policy "Users can create their own profile"
on public.profiles for insert to authenticated
with check (id = (select auth.uid()));

create policy "Users can read their own profile"
on public.profiles for select to authenticated
using (id = (select auth.uid()));

create policy "Users can update their own profile"
on public.profiles for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

create policy "Active shops are public"
on public.barbershops for select to anon, authenticated
using (is_active = true);

create policy "Shop owners can create shops"
on public.barbershops for insert to authenticated
with check (owner_id = (select auth.uid()));

create policy "Shop owners can update their shops"
on public.barbershops for update to authenticated
using (owner_id = (select auth.uid()))
with check (owner_id = (select auth.uid()));

create policy "Active barber profiles are public"
on public.barbers for select to anon, authenticated
using (is_active = true);

create policy "Barbers can create their own profile"
on public.barbers for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "Barbers can update their own profile"
on public.barbers for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy "Active services are public"
on public.barber_services for select to anon, authenticated
using (
  is_active = true
  and exists (
    select 1 from public.barbershops s
    where s.id = barber_services.shop_id and s.is_active = true
  )
);

create policy "Shop owners or assigned barbers can create services"
on public.barber_services for insert to authenticated
with check (
  exists (
    select 1 from public.barbershops s
    where s.id = barber_services.shop_id and s.owner_id = (select auth.uid())
  )
  or exists (
    select 1 from public.barbers b
    where b.id = barber_services.barber_id
      and b.user_id = (select auth.uid())
      and b.shop_id = barber_services.shop_id
  )
);

create policy "Shop owners or assigned barbers can update services"
on public.barber_services for update to authenticated
using (
  exists (
    select 1 from public.barbershops s
    where s.id = barber_services.shop_id and s.owner_id = (select auth.uid())
  )
  or exists (
    select 1 from public.barbers b
    where b.id = barber_services.barber_id
      and b.user_id = (select auth.uid())
      and b.shop_id = barber_services.shop_id
  )
)
with check (
  exists (
    select 1 from public.barbershops s
    where s.id = barber_services.shop_id and s.owner_id = (select auth.uid())
  )
  or exists (
    select 1 from public.barbers b
    where b.id = barber_services.barber_id
      and b.user_id = (select auth.uid())
      and b.shop_id = barber_services.shop_id
  )
);

create policy "Customers and assigned barbers can view bookings"
on public.bookings for select to authenticated
using (
  customer_id = (select auth.uid())
  or exists (
    select 1 from public.barbers b
    where b.id = bookings.barber_id and b.user_id = (select auth.uid())
  )
);

create policy "Customers can request valid bookings"
on public.bookings for insert to authenticated
with check (
  customer_id = (select auth.uid())
  and status = 'pending'
  and starts_at > now()
  and exists (
    select 1
    from public.barber_services sv
    join public.barbers b on b.id = bookings.barber_id
    join public.barbershops s on s.id = bookings.shop_id
    where sv.id = bookings.service_id
      and sv.shop_id = bookings.shop_id
      and (sv.barber_id is null or sv.barber_id = bookings.barber_id)
      and b.shop_id = bookings.shop_id
      and b.is_active = true
      and s.is_active = true
      and sv.is_active = true
  )
);
