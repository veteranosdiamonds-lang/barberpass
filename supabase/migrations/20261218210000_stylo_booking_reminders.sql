-- Send a one-time reminder to both the customer and assigned barber
-- 24 hours and 1 hour before each confirmed booking.
create table if not exists public.booking_reminders (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  reminder_minutes integer not null check (reminder_minutes in (1440, 60)),
  scheduled_for timestamptz not null,
  created_at timestamptz not null default now(),
  unique (booking_id, reminder_minutes, scheduled_for)
);

alter table public.booking_reminders enable row level security;
revoke all on public.booking_reminders from anon, authenticated;
grant all on public.booking_reminders to service_role;

create index if not exists booking_reminders_scheduled_idx
  on public.booking_reminders(scheduled_for);

create or replace function public.dispatch_due_booking_reminders()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_notification_count integer := 0;
begin
  with due_bookings as (
    select
      b.id as booking_id,
      b.customer_id,
      barber.user_id as barber_user_id,
      service.name as service_name,
      reminder.reminder_minutes,
      b.starts_at - make_interval(mins => reminder.reminder_minutes) as scheduled_for
    from public.bookings b
    join public.barbers barber on barber.id = b.barber_id
    join public.barber_services service on service.id = b.service_id
    cross join (values (1440), (60)) as reminder(reminder_minutes)
    where b.status = 'confirmed'
      and b.starts_at - make_interval(mins => reminder.reminder_minutes) <= now()
      and b.starts_at - make_interval(mins => reminder.reminder_minutes) > now() - interval '10 minutes'
  ),
  claimed as (
    insert into public.booking_reminders (booking_id, reminder_minutes, scheduled_for)
    select booking_id, reminder_minutes, scheduled_for
    from due_bookings
    on conflict (booking_id, reminder_minutes, scheduled_for) do nothing
    returning booking_id, reminder_minutes, scheduled_for
  ),
  targets as (
    select distinct
      claimed.booking_id,
      claimed.reminder_minutes,
      due.service_name,
      participant.user_id
    from claimed
    join due_bookings due
      on due.booking_id = claimed.booking_id
      and due.reminder_minutes = claimed.reminder_minutes
      and due.scheduled_for = claimed.scheduled_for
    cross join lateral (values (due.customer_id), (due.barber_user_id)) as participant(user_id)
    where participant.user_id is not null
  ),
  created as (
    insert into public.notifications (user_id, booking_id, type, title, body)
    select
      targets.user_id,
      targets.booking_id,
      case when targets.reminder_minutes = 1440 then 'booking_reminder_24h' else 'booking_reminder_1h' end,
      'Recordatorio de tu cita',
      case
        when targets.reminder_minutes = 1440 then 'Tu cita de ' || targets.service_name || ' es dentro de 24 horas.'
        else 'Tu cita de ' || targets.service_name || ' es dentro de 1 hora.'
      end
    from targets
    returning id
  )
  select count(*)::integer into v_notification_count from created;

  return v_notification_count;
end;
$$;

revoke all on function public.dispatch_due_booking_reminders() from public, anon, authenticated;
grant execute on function public.dispatch_due_booking_reminders() to service_role;
