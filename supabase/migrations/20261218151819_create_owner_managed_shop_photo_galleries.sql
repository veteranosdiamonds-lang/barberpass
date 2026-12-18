create table if not exists public.shop_photos (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.barbershops(id) on delete cascade,
  storage_path text not null unique,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);
create index if not exists shop_photos_shop_order_idx on public.shop_photos(shop_id, sort_order, created_at);
alter table public.shop_photos enable row level security;
grant select on public.shop_photos to anon, authenticated;
grant insert, update, delete on public.shop_photos to authenticated;
create policy "Public can view shop gallery photos" on public.shop_photos for select to anon, authenticated using (true);
create policy "Shop owners can add gallery photos" on public.shop_photos for insert to authenticated
with check (exists (select 1 from public.barbershops s where s.id = shop_id and s.owner_id = (select auth.uid())));
create policy "Shop owners can reorder gallery photos" on public.shop_photos for update to authenticated
using (exists (select 1 from public.barbershops s where s.id = shop_id and s.owner_id = (select auth.uid())))
with check (exists (select 1 from public.barbershops s where s.id = shop_id and s.owner_id = (select auth.uid())));
create policy "Shop owners can delete gallery photos" on public.shop_photos for delete to authenticated
using (exists (select 1 from public.barbershops s where s.id = shop_id and s.owner_id = (select auth.uid())));
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('shop-gallery', 'shop-gallery', true, 10485760, array['image/jpeg', 'image/png', 'image/webp', 'image/heic'])
on conflict (id) do update set public = excluded.public, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;
create policy "Owners can view their gallery storage objects" on storage.objects for select to authenticated
using (bucket_id = 'shop-gallery' and exists (select 1 from public.barbershops s where s.id::text = (storage.foldername(name))[1] and s.owner_id = (select auth.uid())));
create policy "Owners can upload gallery storage objects" on storage.objects for insert to authenticated
with check (bucket_id = 'shop-gallery' and exists (select 1 from public.barbershops s where s.id::text = (storage.foldername(name))[1] and s.owner_id = (select auth.uid())));
create policy "Owners can delete gallery storage objects" on storage.objects for delete to authenticated
using (bucket_id = 'shop-gallery' and exists (select 1 from public.barbershops s where s.id::text = (storage.foldername(name))[1] and s.owner_id = (select auth.uid())));
