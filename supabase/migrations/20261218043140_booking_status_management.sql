grant update on table public.bookings to authenticated;

create policy "Participants can update bookings"
on public.bookings
for update
to authenticated
using (
  customer_id = (select auth.uid())
  or exists (
    select 1 from public.barbers b
    where b.id = bookings.barber_id and b.user_id = (select auth.uid())
  )
  or exists (
    select 1 from public.barbershops s
    where s.id = bookings.shop_id and s.owner_id = (select auth.uid())
  )
)
with check (
  customer_id = (select auth.uid())
  or exists (
    select 1 from public.barbers b
    where b.id = bookings.barber_id and b.user_id = (select auth.uid())
  )
  or exists (
    select 1 from public.barbershops s
    where s.id = bookings.shop_id and s.owner_id = (select auth.uid())
  )
);

create or replace function public.guard_booking_status_changes()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  is_staff boolean;
begin
  if new.customer_id is distinct from old.customer_id
    or new.shop_id is distinct from old.shop_id
    or new.barber_id is distinct from old.barber_id
    or new.service_id is distinct from old.service_id
    or new.starts_at is distinct from old.starts_at
    or new.ends_at is distinct from old.ends_at
    or new.price_at_booking is distinct from old.price_at_booking
    or new.currency is distinct from old.currency
    or new.created_at is distinct from old.created_at then
    raise exception 'Booking details cannot be edited after creation';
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

drop trigger if exists guard_booking_status_changes on public.bookings;
create trigger guard_booking_status_changes
before update on public.bookings
for each row execute function public.guard_booking_status_changes();
