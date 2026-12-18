-- Allow the authenticated shop owner to seed the seven weekly hours
-- from the AFTER INSERT trigger on public.barbershops.
create policy "Owners can create opening hours for their shops"
on public.shop_opening_hours
for insert
to authenticated
with check (
  exists (
    select 1
    from public.barbershops s
    where s.id = shop_opening_hours.shop_id
      and s.owner_id = (select auth.uid())
  )
);
