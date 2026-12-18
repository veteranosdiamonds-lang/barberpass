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

  return new;
end;
$$;
revoke all on function private.require_shop_terms_and_current_commissions() from public, anon, authenticated;
