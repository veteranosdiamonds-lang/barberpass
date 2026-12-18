-- Owner-managed weekly opening hours and booking-window enforcement.
create table if not exists public.shop_opening_hours (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.barbershops(id) on delete cascade,
  weekday smallint not null check (weekday between 0 and 6),
  is_closed boolean not null default false,
  opens_at time not null default time '09:00',
  closes_at time not null default time '18:00',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint shop_opening_hours_valid_range check (opens_at < closes_at),
  constraint shop_opening_hours_unique_day unique (shop_id, weekday)
);

alter table public.shop_opening_hours enable row level security;
grant select on public.shop_opening_hours to anon, authenticated;
grant update (is_closed, opens_at, closes_at, updated_at) on public.shop_opening_hours to authenticated;

create policy "Public can view hours of active shops"
on public.shop_opening_hours for select to anon, authenticated
using (exists (
  select 1 from public.barbershops s
  where s.id = shop_opening_hours.shop_id and s.is_active = true
));

create policy "Owners can manage their shop hours"
on public.shop_opening_hours for update to authenticated
using (exists (
  select 1 from public.barbershops s
  where s.id = shop_opening_hours.shop_id and s.owner_id = (select auth.uid())
))
with check (exists (
  select 1 from public.barbershops s
  where s.id = shop_opening_hours.shop_id and s.owner_id = (select auth.uid())
));

create or replace function public.seed_shop_opening_hours()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  insert into public.shop_opening_hours (shop_id, weekday, is_closed, opens_at, closes_at)
  values
    (new.id, 0, true,  time '09:00', time '18:00'),
    (new.id, 1, false, time '09:00', time '18:00'),
    (new.id, 2, false, time '09:00', time '18:00'),
    (new.id, 3, false, time '09:00', time '18:00'),
    (new.id, 4, false, time '09:00', time '18:00'),
    (new.id, 5, false, time '09:00', time '18:00'),
    (new.id, 6, false, time '09:00', time '18:00')
  on conflict (shop_id, weekday) do nothing;
  return new;
end;
$$;

drop trigger if exists seed_shop_opening_hours_after_insert on public.barbershops;
create trigger seed_shop_opening_hours_after_insert
after insert on public.barbershops
for each row execute function public.seed_shop_opening_hours();

insert into public.shop_opening_hours (shop_id, weekday, is_closed, opens_at, closes_at)
select s.id, d.weekday, d.is_closed, d.opens_at, d.closes_at
from public.barbershops s
cross join (values
  (0::smallint, true,  time '09:00', time '18:00'),
  (1::smallint, false, time '09:00', time '18:00'),
  (2::smallint, false, time '09:00', time '18:00'),
  (3::smallint, false, time '09:00', time '18:00'),
  (4::smallint, false, time '09:00', time '18:00'),
  (5::smallint, false, time '09:00', time '18:00'),
  (6::smallint, false, time '09:00', time '18:00')
) as d(weekday, is_closed, opens_at, closes_at)
on conflict (shop_id, weekday) do nothing;

create or replace function public.validate_booking_business_hours()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  local_start timestamp;
  local_end timestamp;
  opening public.shop_opening_hours%rowtype;
begin
  local_start := new.starts_at at time zone 'America/Caracas';
  local_end := new.ends_at at time zone 'America/Caracas';

  if local_start::date <> local_end::date then
    raise exception 'Bookings must fit within one business day'
      using errcode = '23514';
  end if;

  select * into opening
  from public.shop_opening_hours h
  where h.shop_id = new.shop_id
    and h.weekday = extract(dow from local_start)::smallint;

  if not found or opening.is_closed
    or local_start::time < opening.opens_at
    or local_end::time > opening.closes_at then
    raise exception 'Booking is outside the shop opening hours'
      using errcode = '23514';
  end if;

  return new;
end;
$$;

drop trigger if exists validate_booking_business_hours on public.bookings;
create trigger validate_booking_business_hours
before insert on public.bookings
for each row execute function public.validate_booking_business_hours();
