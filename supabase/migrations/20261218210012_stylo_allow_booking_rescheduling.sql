-- Allow participants to move an upcoming pending or confirmed booking.
-- Keep all booking identity and price snapshots immutable.
create or replace function public.guard_booking_status_changes()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  is_staff boolean;
  service_duration integer;
begin
  if new.customer_id is distinct from old.customer_id
    or new.shop_id is distinct from old.shop_id
    or new.barber_id is distinct from old.barber_id
    or new.service_id is distinct from old.service_id
    or new.price_at_booking is distinct from old.price_at_booking
    or new.currency is distinct from old.currency
    or new.created_at is distinct from old.created_at then
    raise exception 'Booking identity and price cannot be edited'
      using errcode = '23514';
  end if;

  select
    exists (
      select 1 from public.barbers b
      where b.id = old.barber_id and b.user_id = (select auth.uid())
    )
    or exists (
      select 1 from public.barbershops s
      where s.id = old.shop_id and s.owner_id = (select auth.uid())
    )
  into is_staff;

  if new.starts_at is distinct from old.starts_at
    or new.ends_at is distinct from old.ends_at then
    if new.status is distinct from old.status
      or old.status not in ('pending', 'confirmed') then
      raise exception 'Only upcoming pending or confirmed bookings can be rescheduled'
        using errcode = '23514';
    end if;

    if old.starts_at <= now() or new.starts_at <= now() then
      raise exception 'Only future bookings can be rescheduled'
        using errcode = '23514';
    end if;

    if old.customer_id is distinct from (select auth.uid()) and not is_staff then
      raise exception 'Only booking participants can reschedule this booking'
        using errcode = '42501';
    end if;

    select sv.duration_minutes
      into service_duration
    from public.barber_services sv
    where sv.id = old.service_id
      and sv.shop_id = old.shop_id;

    if not found
      or new.ends_at <> new.starts_at + make_interval(mins => service_duration) then
      raise exception 'Booking duration does not match the selected service'
        using errcode = '23514';
    end if;

    return new;
  end if;

  if new.status = 'cancelled'
    and old.status = 'pending'
    and (old.customer_id = (select auth.uid()) or is_staff) then
    return new;
  end if;

  if new.status = 'confirmed' and old.status = 'pending' and is_staff then
    return new;
  end if;

  if new.status = 'completed' and old.status = 'confirmed' and is_staff then
    return new;
  end if;

  if new.status = old.status then return new; end if;
  raise exception 'This booking status transition is not allowed';
end;
$$;

-- Validate the business's local opening hours for both new and moved bookings.
drop trigger if exists validate_booking_business_hours on public.bookings;
drop trigger if exists validate_booking_business_hours_update on public.bookings;
create trigger validate_booking_business_hours
before insert on public.bookings
for each row execute function public.validate_booking_business_hours();

create trigger validate_booking_business_hours_update
before update of starts_at, ends_at on public.bookings
for each row execute function public.validate_booking_business_hours();
