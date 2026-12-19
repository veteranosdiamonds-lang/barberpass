-- Keep the booking notification trigger internal; it is invoked by PostgreSQL triggers only.
alter function public.notify_booking_participants() set search_path = '';
revoke all on function public.notify_booking_participants() from public, anon, authenticated;

-- Cover foreign-key lookups and cascades for notification and push delivery records.
create index if not exists notifications_booking_id_idx
  on public.notifications(booking_id)
  where booking_id is not null;

create index if not exists push_deliveries_booking_id_idx
  on public.push_deliveries(booking_id)
  where booking_id is not null;

create index if not exists push_deliveries_user_id_idx
  on public.push_deliveries(user_id);
