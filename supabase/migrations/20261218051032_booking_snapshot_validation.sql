-- Keep booking snapshots consistent with the active service and barber.
create or replace function public.validate_booking_request()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  service_price numeric;
  service_currency text;
  service_duration integer;
begin
  select sv.price, sv.currency, sv.duration_minutes
    into service_price, service_currency, service_duration
  from public.barber_services sv
  join public.barbers b on b.id = new.barber_id
  join public.barbershops s on s.id = new.shop_id
  where sv.id = new.service_id
    and sv.shop_id = new.shop_id
    and (sv.barber_id is null or sv.barber_id = new.barber_id)
    and sv.is_active = true
    and b.shop_id = new.shop_id
    and b.is_active = true
    and s.is_active = true;

  if not found then
    raise exception 'Selected service, barber, or shop is unavailable'
      using errcode = '23514';
  end if;

  if new.starts_at <= now() then
    raise exception 'Booking must start in the future'
      using errcode = '23514';
  end if;

  if new.ends_at <> new.starts_at + make_interval(mins => service_duration) then
    raise exception 'Booking duration does not match the selected service'
      using errcode = '23514';
  end if;

  if new.price_at_booking is distinct from service_price
    or new.currency is distinct from service_currency then
    raise exception 'Booking price must match the current service price'
      using errcode = '23514';
  end if;

  return new;
end;
$$;

drop trigger if exists validate_booking_request on public.bookings;
create trigger validate_booking_request
before insert on public.bookings
for each row execute function public.validate_booking_request();
