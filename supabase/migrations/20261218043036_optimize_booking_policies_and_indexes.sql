drop index if exists public.barber_services_shop_active_idx;
drop index if exists public.bookings_customer_starts_at_idx;

drop policy if exists "Customers and assigned barbers can view bookings" on public.bookings;
drop policy if exists "Shop owners can view bookings for their shops" on public.bookings;

create policy "Customers barbers and shop owners can view bookings"
on public.bookings
for select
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
);
