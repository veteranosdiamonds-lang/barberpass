create policy "Shop owners and assigned barbers can view their services"
on public.barber_services
for select
to authenticated
using (
  exists (
    select 1
    from public.barbershops s
    where s.id = barber_services.shop_id
      and s.owner_id = (select auth.uid())
  )
  or exists (
    select 1
    from public.barbers b
    where b.id = barber_services.barber_id
      and b.user_id = (select auth.uid())
      and b.shop_id = barber_services.shop_id
  )
);
