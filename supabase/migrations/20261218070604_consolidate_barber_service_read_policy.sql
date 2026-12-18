drop policy if exists "Active services are public" on public.barber_services;
drop policy if exists "Shop owners and assigned barbers can view their services" on public.barber_services;

create policy "Public active services and owner access"
on public.barber_services
for select
to anon, authenticated
using (
  (
    is_active = true
    and exists (
      select 1 from public.barbershops s
      where s.id = barber_services.shop_id and s.is_active = true
    )
  )
  or exists (
    select 1 from public.barbershops s
    where s.id = barber_services.shop_id and s.owner_id = (select auth.uid())
  )
  or exists (
    select 1 from public.barbers b
    where b.id = barber_services.barber_id
      and b.user_id = (select auth.uid())
      and b.shop_id = barber_services.shop_id
  )
);
