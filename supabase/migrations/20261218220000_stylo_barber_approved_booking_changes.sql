-- Barber-approved booking change requests.
create table if not exists public.booking_change_requests (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  requested_by uuid not null references auth.users(id) on delete restrict,
  new_starts_at timestamptz not null,
  new_ends_at timestamptz not null,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected')),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint booking_change_request_time_order check (new_ends_at > new_starts_at),
  constraint booking_change_review_fields check (
    (status = 'pending' and reviewed_by is null and reviewed_at is null)
    or (status in ('approved', 'rejected') and reviewed_by is not null and reviewed_at is not null)
  )
);

create unique index if not exists booking_change_one_pending_per_booking
  on public.booking_change_requests (booking_id) where status = 'pending';
create index if not exists booking_change_requests_booking_created_idx
  on public.booking_change_requests (booking_id, created_at desc);

alter table public.booking_change_requests enable row level security;
revoke all on public.booking_change_requests from anon, authenticated;
grant select, insert, update on public.booking_change_requests to authenticated;

create policy "Booking participants can read change requests"
on public.booking_change_requests for select to authenticated
using (
  exists (
    select 1 from public.bookings b
    where b.id = booking_change_requests.booking_id
      and (
        b.customer_id = (select auth.uid())
        or exists (select 1 from public.barbers br where br.id = b.barber_id and br.user_id = (select auth.uid()))
        or exists (select 1 from public.barbershops s where s.id = b.shop_id and s.owner_id = (select auth.uid()))
      )
  )
);

create policy "Customers can request changes to their own bookings"
on public.booking_change_requests for insert to authenticated
with check (
  requested_by = (select auth.uid())
  and status = 'pending'
  and reviewed_by is null
  and reviewed_at is null
  and exists (
    select 1 from public.bookings b
    where b.id = booking_change_requests.booking_id
      and b.customer_id = (select auth.uid())
      and b.status in ('pending', 'confirmed')
      and b.starts_at > now()
  )
);

create policy "Assigned staff can review booking change requests"
on public.booking_change_requests for update to authenticated
using (
  status = 'pending'
  and exists (
    select 1 from public.bookings b
    where b.id = booking_change_requests.booking_id
      and (
        exists (select 1 from public.barbers br where br.id = b.barber_id and br.user_id = (select auth.uid()))
        or exists (select 1 from public.barbershops s where s.id = b.shop_id and s.owner_id = (select auth.uid()))
      )
  )
)
with check (
  status in ('approved', 'rejected')
  and reviewed_by = (select auth.uid())
  and reviewed_at is not null
  and exists (
    select 1 from public.bookings b
    where b.id = booking_change_requests.booking_id
      and (
        exists (select 1 from public.barbers br where br.id = b.barber_id and br.user_id = (select auth.uid()))
        or exists (select 1 from public.barbershops s where s.id = b.shop_id and s.owner_id = (select auth.uid()))
      )
  )
);

create or replace function public.create_booking_change_request(
  p_booking_id uuid,
  p_new_starts_at timestamptz
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_customer_id uuid;
  v_status text;
  v_current_starts_at timestamptz;
  v_duration integer;
  v_new_ends_at timestamptz;
  v_request_id uuid;
begin
  if (select auth.uid()) is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select b.customer_id, b.status, b.starts_at, sv.duration_minutes
    into v_customer_id, v_status, v_current_starts_at, v_duration
  from public.bookings b
  join public.barber_services sv on sv.id = b.service_id
  where b.id = p_booking_id;

  if not found or v_customer_id <> (select auth.uid()) then
    raise exception 'Booking not found or not owned by this customer' using errcode = '42501';
  end if;
  if v_status not in ('pending', 'confirmed') or v_current_starts_at <= now() then
    raise exception 'Only future active bookings can be changed' using errcode = '23514';
  end if;
  if p_new_starts_at is null or p_new_starts_at <= now() or p_new_starts_at = v_current_starts_at then
    raise exception 'Choose a different future time' using errcode = '23514';
  end if;

  v_new_ends_at := p_new_starts_at + make_interval(mins => v_duration);
  insert into public.booking_change_requests (
    booking_id, requested_by, new_starts_at, new_ends_at
  ) values (
    p_booking_id, (select auth.uid()), p_new_starts_at, v_new_ends_at
  ) returning id into v_request_id;

  return v_request_id;
end;
$$;

create or replace function public.respond_booking_change_request(
  p_request_id uuid,
  p_approve boolean
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_request public.booking_change_requests%rowtype;
  v_is_staff boolean;
begin
  if (select auth.uid()) is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;

  select * into v_request
  from public.booking_change_requests
  where id = p_request_id and status = 'pending'
  for update;

  if not found then
    raise exception 'Pending change request not found' using errcode = 'P0002';
  end if;

  select exists (
    select 1
    from public.bookings b
    where b.id = v_request.booking_id
      and (
        exists (select 1 from public.barbers br where br.id = b.barber_id and br.user_id = (select auth.uid()))
        or exists (select 1 from public.barbershops s where s.id = b.shop_id and s.owner_id = (select auth.uid()))
      )
  ) into v_is_staff;

  if not v_is_staff then
    raise exception 'Only the assigned barber or shop owner can review this request' using errcode = '42501';
  end if;

  update public.booking_change_requests
  set status = case when p_approve then 'approved' else 'rejected' end,
      reviewed_by = (select auth.uid()),
      reviewed_at = now()
  where id = p_request_id;

  if p_approve then
    update public.bookings
    set starts_at = v_request.new_starts_at,
        ends_at = v_request.new_ends_at
    where id = v_request.booking_id;
  end if;
end;
$$;

revoke all on function public.create_booking_change_request(uuid, timestamptz) from public, anon;
revoke all on function public.respond_booking_change_request(uuid, boolean) from public, anon;
grant execute on function public.create_booking_change_request(uuid, timestamptz) to authenticated;
grant execute on function public.respond_booking_change_request(uuid, boolean) to authenticated;

-- A booking's time can only move when a matching request has been approved by staff.
create or replace function public.guard_booking_status_changes()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  is_staff boolean;
  service_duration integer;
  has_approved_request boolean;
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
      or old.status not in ('pending', 'confirmed')
      or old.starts_at <= now()
      or new.starts_at <= now() then
      raise exception 'Only future pending or confirmed bookings can be changed'
        using errcode = '23514';
    end if;

    if not is_staff then
      raise exception 'The barber must approve every booking change'
        using errcode = '42501';
    end if;

    select exists (
      select 1 from public.booking_change_requests r
      where r.booking_id = old.id
        and r.status = 'approved'
        and r.reviewed_by = (select auth.uid())
        and r.new_starts_at = new.starts_at
        and r.new_ends_at = new.ends_at
    ) into has_approved_request;

    if not has_approved_request then
      raise exception 'The barber must approve every booking change'
        using errcode = '42501';
    end if;

    select sv.duration_minutes into service_duration
    from public.barber_services sv
    where sv.id = old.service_id and sv.shop_id = old.shop_id;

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

-- Notifications are created server-side; the existing FCM queue trigger delivers them.
create or replace function public.notify_booking_change_request()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_customer uuid;
  v_owner uuid;
  v_barber_user uuid;
begin
  select b.customer_id, s.owner_id, br.user_id
    into v_customer, v_owner, v_barber_user
  from public.bookings b
  join public.barbershops s on s.id = b.shop_id
  join public.barbers br on br.id = b.barber_id
  where b.id = new.booking_id;

  if tg_op = 'INSERT' then
    if v_owner is not null and v_owner <> new.requested_by then
      insert into public.notifications(user_id, booking_id, type, title, body)
      values (v_owner, new.booking_id, 'booking_change_requested', 'Solicitud de cambio de cita',
        'Un cliente solicita cambiar la fecha u hora de su cita.');
    end if;
    if v_barber_user is not null and v_barber_user <> new.requested_by and v_barber_user is distinct from v_owner then
      insert into public.notifications(user_id, booking_id, type, title, body)
      values (v_barber_user, new.booking_id, 'booking_change_requested', 'Solicitud de cambio de cita',
        'Un cliente solicita cambiar la fecha u hora de su cita.');
    end if;
  elsif new.status = 'rejected' and old.status = 'pending' then
    insert into public.notifications(user_id, booking_id, type, title, body)
    values (v_customer, new.booking_id, 'booking_change_rejected', 'Solicitud de cambio rechazada',
      'El barbero no pudo aceptar el nuevo horario. Tu cita original se mantiene.');
  end if;

  return new;
end;
$$;

revoke all on function public.notify_booking_change_request() from public, anon, authenticated;
drop trigger if exists booking_change_requests_notify on public.booking_change_requests;
create trigger booking_change_requests_notify
after insert or update of status on public.booking_change_requests
for each row execute function public.notify_booking_change_request();
