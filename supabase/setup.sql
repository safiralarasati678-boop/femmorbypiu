-- =========================================================
-- Setup database katalog. Jalankan sekali di Supabase:
-- SQL Editor → New query → tempel seluruh isi file ini → Run.
-- =========================================================

-- 1. Daftar admin (hanya akun di tabel ini yang boleh mengubah katalog)
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.admins enable row level security;
drop policy if exists "admin lihat diri sendiri" on public.admins;
create policy "admin lihat diri sendiri" on public.admins
  for select to authenticated using (user_id = auth.uid());

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;
grant execute on function public.is_admin() to anon, authenticated;

-- 2. Produk
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 80),
  code text not null default '',
  cat text not null default 'Lainnya',
  type text not null default 'tee',
  tags text[] not null default '{}',
  normal integer not null default 0 check (normal >= 0),
  disc integer not null default 0 check (disc >= 0),
  stock text not null default 'ready' check (stock in ('ready', 'po')),
  colors jsonb not null default '[]',
  sizes text[] not null default '{}',
  descr text not null default '',
  photos text[] not null default '{}',
  hidden boolean not null default false,
  created_at timestamptz not null default now()
);
alter table public.products enable row level security;
drop policy if exists "semua lihat produk tampil" on public.products;
drop policy if exists "admin tambah produk" on public.products;
drop policy if exists "admin ubah produk" on public.products;
drop policy if exists "admin hapus produk" on public.products;
create policy "semua lihat produk tampil" on public.products
  for select using (not hidden or public.is_admin());
create policy "admin tambah produk" on public.products
  for insert to authenticated with check (public.is_admin());
create policy "admin ubah produk" on public.products
  for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin hapus produk" on public.products
  for delete to authenticated using (public.is_admin());

-- 3. Info toko (satu baris saja, id = 1)
create table if not exists public.settings (
  id integer primary key default 1 check (id = 1),
  store text, title text, text text, wa text, addr text, hours text
);
alter table public.settings enable row level security;
drop policy if exists "semua lihat info toko" on public.settings;
drop policy if exists "admin tambah info toko" on public.settings;
drop policy if exists "admin ubah info toko" on public.settings;
create policy "semua lihat info toko" on public.settings for select using (true);
create policy "admin tambah info toko" on public.settings
  for insert to authenticated with check (public.is_admin());
create policy "admin ubah info toko" on public.settings
  for update to authenticated using (public.is_admin()) with check (public.is_admin());

grant select on public.products, public.settings to anon, authenticated;
grant insert, update, delete on public.products, public.settings to authenticated;

-- 4. Tempat foto (bucket publik: semua bisa melihat, hanya admin mengunggah/menghapus)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 10485760, array['image/jpeg', 'image/png', 'image/webp', 'image/gif'])
on conflict (id) do update set public = true;

drop policy if exists "admin lihat foto" on storage.objects;
drop policy if exists "admin unggah foto" on storage.objects;
drop policy if exists "admin ubah foto" on storage.objects;
drop policy if exists "admin hapus foto" on storage.objects;
create policy "admin lihat foto" on storage.objects
  for select to authenticated using (bucket_id = 'photos' and public.is_admin());
create policy "admin unggah foto" on storage.objects
  for insert to authenticated with check (bucket_id = 'photos' and public.is_admin());
create policy "admin ubah foto" on storage.objects
  for update to authenticated using (bucket_id = 'photos' and public.is_admin());
create policy "admin hapus foto" on storage.objects
  for delete to authenticated using (bucket_id = 'photos' and public.is_admin());

-- 5. Data contoh (boleh dihapus nanti dari menu Admin)
insert into public.settings (id, store, title, text, wa, addr, hours) values
(1, 'femmorbypiu', 'Koleksi natural, harga lebih ringan',
 'Linen, katun, dan rajut dalam warna tanah. Pilih, simpan ke daftar belanja, lalu pesan lewat WhatsApp.',
 '6285190023040', 'Jl. Kenanga No. 12, Kemang, Jakarta Selatan',
 'Buka Senin–Sabtu, 10.00–18.00. Bisa ambil pesanan langsung di toko.')
on conflict (id) do nothing;

insert into public.products (name, code, cat, type, tags, normal, disc, stock, colors, sizes, descr, created_at)
select * from (values
 ('Kemeja Linen Oversize','SS-101','Atasan','shirt',array['best'],189000,40000,'ready','[{"n":"Sage","h":"#8a9270"},{"n":"Pasir","h":"#cdb99c"},{"n":"Gading","h":"#f1ebdd"}]'::jsonb,array['S','M','L','XL'],'Linen campur katun, adem, potongan longgar dengan kancing kayu.',now() - interval '9 day'),
 ('Kaus Katun Organik','SS-102','Atasan','tee',array['best','mega'],119000,35000,'ready','[{"n":"Olive","h":"#727957"},{"n":"Krem","h":"#efe6d3"},{"n":"Cokelat","h":"#8b6b4e"}]'::jsonb,array['S','M','L','XL','XXL'],'Katun organik 24s, jahitan rapi, tidak menerawang.',now() - interval '11 day'),
 ('Outer Rajut Cardigan','SS-103','Outer','jacket',array['new'],249000,30000,'po','[{"n":"Oat","h":"#d9c9ae"},{"n":"Moss","h":"#5f6649"}]'::jsonb,array['All size'],'Rajut tebal lembut, saku depan, cocok untuk ruangan ber-AC.',now() - interval '2 day'),
 ('Celana Kulot Linen','SS-104','Bawahan','pants',array['best'],169000,35000,'ready','[{"n":"Tan","h":"#bca78d"},{"n":"Hitam arang","h":"#3b3a33"},{"n":"Sage","h":"#8a9270"}]'::jsonb,array['S','M','L','XL'],'Pinggang karet belakang, kaki lebar, panjang semata kaki.',now() - interval '13 day'),
 ('Dress Midi Katun','SS-105','Dress','dress',array['new','mega'],279000,60000,'ready','[{"n":"Terakota muda","h":"#c49a7c"},{"n":"Olive","h":"#727957"}]'::jsonb,array['S','M','L'],'Katun rayon jatuh, tali pinggang, ada saku samping.',now() - interval '3 day'),
 ('Rok Plisket Panjang','SS-106','Bawahan','skirt',array['mega'],149000,45000,'ready','[{"n":"Mocca","h":"#a88a6d"},{"n":"Krem","h":"#efe6d3"},{"n":"Moss","h":"#5f6649"}]'::jsonb,array['All size'],'Plisket permanen, tidak mudah kusut, pinggang karet.',now() - interval '15 day'),
 ('Jaket Kanvas Utility','SS-107','Outer','jacket',array['best'],329000,50000,'po','[{"n":"Khaki","h":"#a39a72"},{"n":"Olive tua","h":"#575c42"}]'::jsonb,array['M','L','XL'],'Kanvas tebal, empat saku, ritsleting logam.',now() - interval '10 day'),
 ('Tote Bag Kanvas','SS-108','Aksesoris','bag',array['new'],89000,15000,'ready','[{"n":"Natural","h":"#e6dcc6"},{"n":"Olive","h":"#727957"}]'::jsonb,array['35 x 40 cm'],'Kanvas 12oz, saku dalam, muat laptop 14 inci.',now() - interval '4 day'),
 ('Bucket Hat Linen','SS-109','Aksesoris','hat',array['mega'],79000,25000,'ready','[{"n":"Pasir","h":"#cdb99c"},{"n":"Sage","h":"#8a9270"},{"n":"Cokelat","h":"#8b6b4e"}]'::jsonb,array['All size'],'Linen dua lapis, bisa dilipat, lingkar kepala 56–58 cm.',now() - interval '16 day'),
 ('Kemeja Lengan Pendek Rami','SS-110','Atasan','shirt',array['new'],179000,20000,'po','[{"n":"Gading","h":"#f1ebdd"},{"n":"Tan","h":"#bca78d"}]'::jsonb,array['M','L','XL'],'Serat rami alami, tekstur khas, makin lembut setelah dicuci.',now() - interval '1 day'),
 ('Celana Chino Lurus','SS-111','Bawahan','pants',array['mega'],199000,55000,'ready','[{"n":"Khaki","h":"#a39a72"},{"n":"Krem","h":"#efe6d3"}]'::jsonb,array['28','30','32','34'],'Katun twill stretch, potongan lurus, nyaman seharian.',now() - interval '14 day'),
 ('Dress Kemeja Linen','SS-112','Dress','dress',array['best'],299000,50000,'ready','[{"n":"Sage","h":"#8a9270"},{"n":"Pasir","h":"#cdb99c"}]'::jsonb,array['S','M','L','XL'],'Dress kancing penuh, kerah kecil, sabuk kain lepas-pasang.',now() - interval '12 day')
) as v(name, code, cat, type, tags, normal, disc, stock, colors, sizes, descr, created_at)
where not exists (select 1 from public.products);

-- =========================================================
-- 6. JADIKAN AKUN ANDA ADMIN
-- Buat dulu akunnya: Authentication → Users → Add user → Create new user
-- (isi email & kata sandi, centang "Auto Confirm User").
-- Lalu ganti email di bawah dan jalankan baris ini saja:
--
-- insert into public.admins (user_id)
-- select id from auth.users where email = 'email-admin@contoh.com';
-- =========================================================

-- 7. Kolom stok (kosong = tidak dibatasi, 0 = sold out)
alter table public.products add column if not exists stok integer check (stok >= 0);
