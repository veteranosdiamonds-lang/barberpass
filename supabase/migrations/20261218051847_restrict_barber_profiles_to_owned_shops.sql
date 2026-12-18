-- Prevent authenticated users from attaching themselves to another business as staff.
drop policy if exists "Barbers can create their own profile" on public.barbers;
drop policy if exists "Barbers can update their own profile" on public.barbers;

create policy "Users can create barber profiles for their own shops"
on public.barbers
for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and (
    shop_id is null
    or exists (
      select 1
      from public.barbershops s
      where s.id = barbers.shop_id
        and s.owner_id = (select auth.uid())
    )
  )
);

create policy "Users can update barber profiles for their own shops"
on public.barbers
for update
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and (
    shop_id is null
    or exists (
      select 1
      from public.barbershops s
      where s.id = barbers.shop_id
        and s.owner_id = (select auth.uid())
    )
  )
);

-- Cover the remaining booking foreign keys used by detail joins.
create index if not exists bookings_service_id_idx
  on public.bookings (service_id);
create index if not exists bookings_shop_id_idx
  on public.bookings (shop_id);
