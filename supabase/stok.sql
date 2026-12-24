-- Tambah kolom stok ke tabel produk. Jalankan sekali di SQL Editor Supabase.
-- Kosong (null) = stok tidak dibatasi, 0 = sold out.
alter table public.products add column if not exists stok integer check (stok >= 0);
