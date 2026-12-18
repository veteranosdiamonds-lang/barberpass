create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

alter table public.bookings
  add column if not exists payment_method text not null default 'pay_at_shop'
  check (payment_method in ('pago_movil', 'cash', 'pay_at_shop'));

create table if not exists public.shop_commission_terms (
  shop_id uuid primary key references public.barbershops(id) on delete cascade,
  commission_rate numeric(5,4) not null default 0.0500
    check (commission_rate = 0.0500),
  accepted_by uuid not null references auth.users(id) on delete restrict,
  accepted_at timestamptz not null default now(),
  is_active boolean not null default true
);

create table if not exists public.shop_payment_methods (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.barbershops(id) on delete cascade,
  method text not null check (method in ('pago_movil', 'cash', 'pay_at_shop')),
  is_enabled boolean not null default false,
  bank_name text,
  phone_number text,
  document_type text check (document_type is null or document_type in ('V', 'E', 'J', 'G')),
  document_number text,
  account_holder text,
  instructions text,
  updated_at timestamptz not null default now(),
  unique (shop_id, method)
);

create table if not exists public.commission_entries (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings(id) on delete restrict,
  shop_id uuid not null references public.barbershops(id) on delete restrict,
  commission_rate numeric(5,4) not null check (commission_rate = 0.0500),
  amount numeric(14,2) not null check (amount >= 0),
  currency text not null check (currency in ('USD', 'VES')),
  status text not null default 'due' check (status in ('due', 'paid', 'waived')),
  earned_at timestamptz not null default now(),
  due_at timestamptz not null default (now() + interval '7 days')
);

create index if not exists commission_entries_shop_due_idx
  on public.commission_entries (shop_id, due_at)
  where status = 'due';

alter table public.shop_commission_terms enable row level security;
alter table public.shop_payment_methods enable row level security;
alter table public.commission_entries enable row level security;

revoke all on table public.shop_commission_terms,
  public.shop_payment_methods, public.commission_entries
from anon, authenticated;

grant select, insert on table public.shop_commission_terms to authenticated;
grant select on table public.shop_payment_methods to anon, authenticated;
grant insert, update, delete on table public.shop_payment_methods to authenticated;
grant select on table public.commission_entries to authenticated;

create policy "Shop owners can read their commission terms"
on public.shop_commission_terms for select to authenticated
using (exists (
  select 1 from public.barbershops s
  where s.id = shop_commission_terms.shop_id
    and s.owner_id = (select auth.uid())
));

create policy "Shop owners can accept the standard commission terms"
on public.shop_commission_terms for insert to authenticated
with check (
  accepted_by = (select auth.uid())
  and commission_rate = 0.0500
  and is_active = true
  and exists (
    select 1 from public.barbershops s
    where s.id = shop_commission_terms.shop_id
      and s.owner_id = (select auth.uid())
  )
);

create policy "Enabled payment methods for active shops are public"
on public.shop_payment_methods for select to anon, authenticated
using (
  is_enabled = true
  and exists (
    select 1 from public.barbershops s
    where s.id = shop_payment_methods.shop_id and s.is_active = true
  )
);

create policy "Shop owners manage their payment methods"
on public.shop_payment_methods for insert to authenticated
with check (exists (
  select 1 from public.barbershops s
  where s.id = shop_payment_methods.shop_id
    and s.owner_id = (select auth.uid())
));

create policy "Shop owners update their payment methods"
on public.shop_payment_methods for update to authenticated
using (exists (
  select 1 from public.barbershops s
  where s.id = shop_payment_methods.shop_id
    and s.owner_id = (select auth.uid())
))
with check (exists (
  select 1 from public.barbershops s
  where s.id = shop_payment_methods.shop_id
    and s.owner_id = (select auth.uid())
));

create policy "Shop owners delete their payment methods"
on public.shop_payment_methods for delete to authenticated
using (exists (
  select 1 from public.barbershops s
  where s.id = shop_payment_methods.shop_id
    and s.owner_id = (select auth.uid())
));

create policy "Shop owners can read their commission entries"
on public.commission_entries for select to authenticated
using (exists (
  select 1 from public.barbershops s
  where s.id = commission_entries.shop_id
    and s.owner_id = (select auth.uid())
));

create or replace function private.guard_booking_payment_method()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.payment_method is distinct from old.payment_method then
    raise exception 'Payment method cannot be changed after booking creation';
  end if;
  return new;
end;
$$;

drop trigger if exists guard_booking_payment_method on public.bookings;
create trigger guard_booking_payment_method
before update on public.bookings
for each row execute function private.guard_booking_payment_method();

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

drop trigger if exists require_shop_terms_and_current_commissions on public.bookings;
create trigger require_shop_terms_and_current_commissions
before insert on public.bookings
for each row execute function private.require_shop_terms_and_current_commissions();

create or replace function private.create_booking_commission_entry()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  rate numeric(5,4);
begin
  if new.status = 'completed' and old.status is distinct from 'completed' then
    select t.commission_rate into rate
    from public.shop_commission_terms t
    where t.shop_id = new.shop_id and t.is_active = true;

    if rate is not null then
      insert into public.commission_entries (
        booking_id, shop_id, commission_rate, amount, currency, earned_at, due_at
      ) values (
        new.id, new.shop_id, rate,
        round(new.price_at_booking * rate, 2),
        new.currency, now(), now() + interval '7 days'
      )
      on conflict (booking_id) do nothing;
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.create_booking_commission_entry() from public, anon, authenticated;

drop trigger if exists create_booking_commission_entry on public.bookings;
create trigger create_booking_commission_entry
after update of status on public.bookings
for each row execute function private.create_booking_commission_entry();
