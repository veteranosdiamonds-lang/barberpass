drop policy if exists "Enabled payment methods for active shops are public" on public.shop_payment_methods;
drop policy if exists "Shop owners can read all their payment methods" on public.shop_payment_methods;

create policy "Customers and owners can read payment methods"
on public.shop_payment_methods for select to anon, authenticated
using (
  (
    is_enabled = true
    and exists (
      select 1 from public.barbershops s
      where s.id = shop_payment_methods.shop_id and s.is_active = true
    )
  )
  or exists (
    select 1 from public.barbershops s
    where s.id = shop_payment_methods.shop_id
      and s.owner_id = (select auth.uid())
  )
);

create index if not exists shop_commission_terms_accepted_by_idx
  on public.shop_commission_terms (accepted_by);
