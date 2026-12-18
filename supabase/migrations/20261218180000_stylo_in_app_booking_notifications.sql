create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  booking_id uuid references public.bookings(id) on delete cascade,
  type text not null,
  title text not null,
  body text not null,
  created_at timestamptz not null default now(),
  read_at timestamptz
);

create index if not exists notifications_user_created_idx
  on public.notifications(user_id, created_at desc);

alter table public.notifications enable row level security;

drop policy if exists "Users can read their own notifications" on public.notifications;
create policy "Users can read their own notifications"
  on public.notifications for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can mark their own notifications read" on public.notifications;
create policy "Users can mark their own notifications read"
  on public.notifications for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

revoke insert, delete on public.notifications from anon, authenticated;
grant select, update on public.notifications to authenticated;

create or replace function public.notify_booking_participants()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_owner uuid;
  v_barber_user uuid;
  v_customer uuid;
  v_title text;
  v_body text;
  v_type text;
  v_when text;
begin
  select b.owner_id into v_owner from public.barbershops b where b.id = new.shop_id;
  select br.user_id into v_barber_user from public.barbers br where br.id = new.barber_id;
  v_customer := new.customer_id;
  v_when := to_char(new.starts_at at time zone 'UTC', 'DD/MM/YYYY "a las" HH24:MI');

  if tg_op = 'INSERT' then
    v_type := 'booking_created';
    v_title := 'Nueva solicitud de cita';
    v_body := 'Tu solicitud para ' || v_when || ' fue enviada.';
    insert into public.notifications(user_id, booking_id, type, title, body)
      values (v_customer, new.id, v_type, v_title, v_body);

    v_title := 'Nueva solicitud de reserva';
    v_body := 'Tienes una solicitud para ' || v_when || '.';
    if v_owner is not null and v_owner <> v_customer then
      insert into public.notifications(user_id, booking_id, type, title, body)
        values (v_owner, new.id, v_type, v_title, v_body);
    end if;
    if v_barber_user is not null and v_barber_user <> v_customer and v_barber_user is distinct from v_owner then
      insert into public.notifications(user_id, booking_id, type, title, body)
        values (v_barber_user, new.id, v_type, v_title, v_body);
    end if;
    return new;
  end if;

  if new.status is distinct from old.status then
    v_type := 'booking_status';
    v_title := case new.status
      when 'confirmed' then 'Cita confirmada'
      when 'cancelled' then 'Cita cancelada'
      when 'completed' then 'Cita completada'
      else 'Actualización de tu cita' end;
    v_body := case new.status
      when 'confirmed' then 'Tu cita del ' || v_when || ' está confirmada.'
      when 'cancelled' then 'La cita del ' || v_when || ' fue cancelada.'
      when 'completed' then 'La cita del ' || v_when || ' fue marcada como completada.'
      else 'El estado de tu cita cambió.' end;
  elsif new.starts_at is distinct from old.starts_at then
    v_type := 'booking_rescheduled';
    v_title := 'Cita reprogramada';
    v_body := 'La cita ahora es el ' || v_when || '.';
  else
    return new;
  end if;

  insert into public.notifications(user_id, booking_id, type, title, body)
    values (v_customer, new.id, v_type, v_title, v_body);
  if v_owner is not null and v_owner <> v_customer then
    insert into public.notifications(user_id, booking_id, type, title, body)
      values (v_owner, new.id, v_type, v_title, v_body);
  end if;
  if v_barber_user is not null and v_barber_user <> v_customer and v_barber_user is distinct from v_owner then
    insert into public.notifications(user_id, booking_id, type, title, body)
      values (v_barber_user, new.id, v_type, v_title, v_body);
  end if;
  return new;
end;
$$;

drop trigger if exists bookings_notify_participants on public.bookings;
create trigger bookings_notify_participants
after insert or update of status, starts_at on public.bookings
for each row execute function public.notify_booking_participants();

alter publication supabase_realtime add table public.notifications;
