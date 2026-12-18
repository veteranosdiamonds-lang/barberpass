create policy "Shop owners can read all their payment methods"
on public.shop_payment_methods for select to authenticated
using (exists (
  select 1 from public.barbershops s
  where s.id = shop_payment_methods.shop_id
    and s.owner_id = (select auth.uid())
));

create or replace function private.require_shop_terms_and_current_commissions()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.shop_commission_terms t
    where t.shop_id = new.shop_id and t.is_active = true
  ) then
    raise exception 'This establishment has not accepted Stylo commission terms'
      using errcode = '23514';
  end if;

  if not exists (
    select 1 from public.shop_payment_methods pm
    where pm.shop_id = new.shop_id
      and pm.method = new.payment_method
      and pm.is_enabled = true
  ) then
    raise exception 'The selected payment method is not enabled by this establishment'
      using errcode = '23514';
  end if;

  if exists (
    select 1 from public.commission_entries ce
    where ce.shop_id = new.shop_id
      and ce.status = 'due'
      and ce.due_at < now()
  ) then
    raise exception 'This establishment has overdue Stylo commissions'
      using errcode = '23514';
  end if;

  return new;
end;
$$;
revoke all on function private.require_shop_terms_and_current_commissions() from public, anon, authenticated;
