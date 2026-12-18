create table if not exists public.push_deliveries (
  id uuid primary key default gen_random_uuid(),
  notification_id uuid not null references public.notifications(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  token text not null,
  title text not null,
  body text not null,
  notification_type text not null,
  booking_id uuid references public.bookings(id) on delete set null,
  status text not null default 'pending' check (status in ('pending', 'sent', 'failed')),
  attempts integer not null default 0,
  last_error text,
  created_at timestamptz not null default now(),
  sent_at timestamptz,
  unique (notification_id, token)
);

create index if not exists push_deliveries_pending_idx
  on public.push_deliveries(created_at)
  where status = 'pending';

alter table public.push_deliveries enable row level security;
revoke all on public.push_deliveries from anon, authenticated;
grant all on public.push_deliveries to service_role;

create or replace function public.enqueue_notification_push()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.push_deliveries (
    notification_id, user_id, token, title, body, notification_type, booking_id
  )
  select
    new.id, new.user_id, pt.token, new.title, new.body, new.type, new.booking_id
  from public.push_tokens pt
  where pt.user_id = new.user_id
  on conflict (notification_id, token) do nothing;

  return new;
end;
$$;

revoke all on function public.enqueue_notification_push() from public, anon, authenticated;

drop trigger if exists notifications_enqueue_push on public.notifications;
create trigger notifications_enqueue_push
  after insert on public.notifications
  for each row execute function public.enqueue_notification_push();
