drop trigger if exists guard_booking_payment_method on public.bookings;
drop trigger if exists require_shop_terms_and_current_commissions on public.bookings;
drop trigger if exists create_booking_commission_entry on public.bookings;
drop function if exists private.guard_booking_payment_method();
drop function if exists private.require_shop_terms_and_current_commissions();
drop function if exists private.create_booking_commission_entry();
drop table if exists public.commission_entries;
drop table if exists public.shop_commission_terms;
alter table public.bookings drop column if exists payment_method;
