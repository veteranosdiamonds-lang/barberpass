-- Store each business's IANA timezone so booking hours work outside Caracas too.
alter table public.barbershops
  add column if not exists timezone text not null default 'America/Caracas';

create or replace function public.validate_booking_business_hours()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  local_start timestamp;
  local_end timestamp;
  shop_timezone text;
  opening public.shop_opening_hours%rowtype;
begin
  select s.timezone
    into shop_timezone
  from public.barbershops s
  where s.id = new.shop_id;

  if not found or shop_timezone is null or length(trim(shop_timezone)) = 0 then
    raise exception 'Shop timezone is not configured' using errcode = '23514';
  end if;

  local_start := new.starts_at at time zone shop_timezone;
  local_end := new.ends_at at time zone shop_timezone;

  if local_start::date <> local_end::date then
    raise exception 'Bookings must fit within one business day'
      using errcode = '23514';
  end if;

  select *
    into opening
  from public.shop_opening_hours h
  where h.shop_id = new.shop_id
    and h.weekday = extract(dow from local_start)::smallint;

  if not found
    or opening.is_closed
    or local_start::time < opening.opens_at
    or local_end::time > opening.closes_at then
    raise exception 'Booking is outside the shop opening hours'
      using errcode = '23514';
  end if;

  return new;
end;
$$;

create or replace function public.get_available_booking_slots(
  p_shop_id uuid,
  p_barber_id uuid,
  p_service_id uuid,
  p_date date
)
returns table (
  starts_at timestamptz,
  local_time text
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  opening public.shop_opening_hours%rowtype;
  service_duration integer;
  shop_timezone text;
  local_start timestamp;
  slot_start timestamptz;
  slot_end timestamptz;
  slot_offset integer;
  last_offset integer;
begin
  if auth.uid() is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select sv.duration_minutes, s.timezone
    into service_duration, shop_timezone
  from public.barber_services sv
  join public.barbers b on b.id = p_barber_id
  join public.barbershops s on s.id = p_shop_id
  where sv.id = p_service_id
    and sv.shop_id = p_shop_id
    and (sv.barber_id is null or sv.barber_id = p_barber_id)
    and sv.is_active = true
    and b.shop_id = p_shop_id
    and b.is_active = true
    and s.is_active = true;

  if not found then
    return;
  end if;

  if shop_timezone is null or length(trim(shop_timezone)) = 0 then
    raise exception 'Shop timezone is not configured' using errcode = '23514';
  end if;

  select *
    into opening
  from public.shop_opening_hours h
  where h.shop_id = p_shop_id
    and h.weekday = extract(dow from p_date)::smallint;

  if not found or opening.is_closed then
    return;
  end if;

  last_offset := floor(
    (extract(epoch from (opening.closes_at - opening.opens_at)) / 60
      - service_duration) / 30
  )::integer;

  if last_offset < 0 then
    return;
  end if;

  for slot_offset in 0..last_offset loop
    local_start := p_date + opening.opens_at + make_interval(mins => slot_offset * 30);
    slot_start := local_start at time zone shop_timezone;
    slot_end := slot_start + make_interval(mins => service_duration);

    if slot_start > now()
      and not exists (
        select 1
        from public.bookings booking
        where booking.barber_id = p_barber_id
          and booking.status in ('pending', 'confirmed')
          and tstzrange(booking.starts_at, booking.ends_at, '[)')
              && tstzrange(slot_start, slot_end, '[)')
      ) then
      starts_at := slot_start;
      local_time := to_char(local_start, 'HH12:MI AM');
      return next;
    end if;
  end loop;
end;
$$;

revoke all on function public.get_available_booking_slots(uuid, uuid, uuid, date)
  from public, anon;
grant execute on function public.get_available_booking_slots(uuid, uuid, uuid, date)
  to authenticated;
