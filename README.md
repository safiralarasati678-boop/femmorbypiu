# Katalog Sage & Sand

Website katalog fashion. Pembeli melihat produk, memilih warna dan ukuran, lalu memesan lewat WhatsApp.
Admin menambah, mengubah, dan menghapus produk serta foto dari halaman Admin.

- Website: GitHub Pages (gratis)
- Data produk dan foto: Supabase (gratis untuk skala kecil)

## Pemasangan (sekali saja)

### 1. Buat proyek Supabase
1. Daftar di https://supabase.com, lalu klik **New project**. Isi nama dan kata sandi database, pilih region **Southeast Asia (Singapore)**.
2. Tunggu sampai proyek siap (±2 menit).

### 2. Buat tabel dan tempat foto
1. Di Supabase, buka **SQL Editor** → **New query**.
2. Salin seluruh isi file `supabase/setup.sql`, tempel, lalu klik **Run**.

### 3. Buat akun admin
1. Buka **Authentication** → **Users** → **Add user** → **Create new user**.
2. Isi email dan kata sandi admin, centang **Auto Confirm User**, lalu simpan.
3. Kembali ke **SQL Editor**, jalankan (ganti emailnya):
   ```sql
   insert into public.admins (user_id)
   select id from auth.users where email = 'email-admin@contoh.com';
   ```
4. Disarankan: **Authentication** → **Sign In / Providers** → matikan **Allow new users to sign up**, supaya tidak ada orang lain yang bisa mendaftar.

### 4. Sambungkan website ke Supabase
1. Di Supabase, buka **Project Settings** → **API** (atau tombol **Connect**).
2. Salin **Project URL** dan kunci **anon / publishable**.
3. Buka file `config.js`, ganti kedua isian `GANTI-...` dengan nilai tersebut, lalu simpan ke GitHub.
   Jangan pernah memakai kunci **service_role / secret** di file ini.

### 5. Aktifkan GitHub Pages
1. Di GitHub, buka repo → **Settings** → **Pages**.
2. Pada **Build and deployment**, pilih **Deploy from a branch**, branch **main**, folder **/ (root)**, lalu **Save**.
3. Setelah 1–2 menit, website tampil di `https://safiralarasati678-boop.github.io/femmorbypiu/`.

## Cara memakai halaman Admin
- Buka `https://safiralarasati678-boop.github.io/femmorbypiu/#admin`, lalu masuk dengan email dan kata sandi admin.
- Menu **Admin** hanya muncul di navigasi setelah admin masuk. Pembeli tidak melihatnya.
- **Produk**: tambah produk, unggah foto (foto pertama jadi foto utama), atur harga, diskon, etalase, warna, ukuran, atau sembunyikan produk.
- **Info toko**: nama toko, teks banner, nomor WhatsApp (format 62…), alamat, dan jam buka.
- Untuk menambah admin lain, ulangi langkah 3.

## Keamanan
- Siapa saja bisa **melihat** produk yang tidak disembunyikan.
- Hanya akun yang terdaftar di tabel `admins` yang bisa menambah, mengubah, menghapus produk, atau mengunggah foto. Aturan ini dijaga oleh database (Row Level Security), bukan hanya oleh tampilan halaman.

## File
- `index.html`: seluruh halaman (katalog, daftar belanja, admin)
- `config.js`: alamat dan kunci publik Supabase
- `supabase/setup.sql`: skrip pembuatan database, aturan akses, dan data contoh
