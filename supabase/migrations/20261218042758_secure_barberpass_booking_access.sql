create extension if not exists btree_gist with schema extensions;

alter table public.bookings
  add constraint bookings_no_overlapping_barber_slots
  exclude using gist (
    barber_id with =,
    tstzrange(starts_at, ends_at, '[)') with &&
  )
  where (status in ('pending', 'confirmed'));

revoke all privileges on table
  public.profiles,
  public.barbershops,
  public.barbers,
  public.barber_services,
  public.bookings
from anon, authenticated;

grant select on table
  public.barbershops,
  public.barbers,
  public.barber_services
to anon, authenticated;

grant select, insert, update on table public.profiles to authenticated;
grant insert, update on table public.barbershops to authenticated;
grant insert, update on table public.barbers to authenticated;
grant insert, update on table public.barber_services to authenticated;
grant select, insert on table public.bookings to authenticated;

create policy "Shop owners can view bookings for their shops"
on public.bookings
for select
to authenticated
using (
  exists (
    select 1 from public.barbershops s
    where s.id = bookings.shop_id
      and s.owner_id = (select auth.uid())
  )
);

create index if not exists bookings_customer_starts_at_idx
  on public.bookings (customer_id, starts_at desc);

create index if not exists bookings_barber_starts_at_idx
  on public.bookings (barber_id, starts_at)
  where status in ('pending', 'confirmed');

create index if not exists barber_services_shop_active_idx
  on public.barber_services (shop_id, is_active);

create index if not exists barbers_shop_active_idx
  on public.barbers (shop_id, is_active);
