alter table public.push_deliveries
  drop constraint if exists push_deliveries_status_check;

alter table public.push_deliveries
  add constraint push_deliveries_status_check
  check (status in ('pending', 'processing', 'sent', 'failed'));

create index if not exists push_deliveries_processing_idx
  on public.push_deliveries(status, created_at);
