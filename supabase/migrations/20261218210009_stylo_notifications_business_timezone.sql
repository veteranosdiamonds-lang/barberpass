-- Format booking notifications using the barber shop's configured local timezone.
create or replace function public.notify_booking_participants()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_owner uuid;
  v_barber_user uuid;
  v_customer uuid;
  v_timezone text;
  v_title text;
  v_body text;
  v_type text;
  v_when text;
begin
  select b.owner_id, b.timezone
    into v_owner, v_timezone
  from public.barbershops b
  where b.id = new.shop_id;

  select br.user_id into v_barber_user
  from public.barbers br
  where br.id = new.barber_id;

  v_customer := new.customer_id;
  v_when := to_char(
    new.starts_at at time zone coalesce(nullif(trim(v_timezone), ''), 'UTC'),
    'DD/MM/YYYY "a las" HH24:MI'
  );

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

-- The trigger remains internal; only PostgreSQL invokes this function.
alter function public.notify_booking_participants() set search_path = '';
revoke all on function public.notify_booking_participants() from public, anon, authenticated;
