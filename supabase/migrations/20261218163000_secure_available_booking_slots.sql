-- Return only free appointment times. Booking rows stay private under RLS.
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
  local_start timestamp;
  slot_start timestamptz;
  slot_end timestamptz;
  slot_offset integer;
  last_offset integer;
begin
  if auth.uid() is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select sv.duration_minutes
    into service_duration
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
    slot_start := local_start at time zone 'America/Caracas';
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
