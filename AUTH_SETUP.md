# ZonaGo — setup Supabase Auth

## 1. Isi konfigurasi publik

Edit `supabase-config.js`:
- `url`: URL proyek Supabase (sudah diisi untuk proyek ZonaGo).
- `anonKey`: isi **Publishable key** (format `sb_publishable_...`) atau legacy anon key dari Project Settings → API Keys.

Kunci publishable/anon memang boleh berada di browser. **Jangan pernah** memasukkan `service_role`, secret key, atau password database ke HTML/JavaScript.

Kedua halaman memuat Supabase JS v2 dari CDN dan konfigurasi bersama ini:
- `ZonaGo.html`
- `Sosmed - Panel Developer.html`

Pastikan `supabase-config.js` di-host pada folder yang sama dengan kedua HTML.

## 2. Aktifkan Auth

Di Supabase Dashboard → Authentication → Providers → Email, aktifkan Email provider. Atur Site URL dan Redirect URLs ke domain hosting ZonaGo. Untuk uji awal, gunakan email confirmation; pengguna harus mengonfirmasi email sebelum login bila pengaturan proyek mewajibkannya.

Aplikasi memakai:
- `auth.signUp({ email, password, options.data.full_name })`
- `auth.signInWithPassword()`
- `auth.getSession()`
- `auth.onAuthStateChange()`
- `auth.signOut()`
- `auth.resetPasswordForEmail()`

Supabase Auth mengelola password, access token, refresh token, masa berlaku, dan refresh session. Tidak ada hash password buatan sendiri atau token buatan aplikasi. SDK menyimpan sesi pada storage browser secara default.

## 3. Siapkan akses Panel Developer

Jalankan seluruh isi `setup-auth.sql` di Supabase SQL Editor. Buat akun admin melalui form Daftar ZonaGo, lalu konfirmasi emailnya.

Setelah itu, jalankan query pemberian hak admin di bagian bawah `setup-auth.sql`, ganti `EMAIL_ADMIN_ANDA` dengan email akun admin.

Panel memeriksa baris `public.admin_users` untuk `auth.uid()` yang sedang login. RLS hanya mengizinkan pengguna membaca baris miliknya sendiri. Tidak ada endpoint dari browser untuk membuat atau mengubah hak admin. Penambahan/pencabutan admin dilakukan dari SQL Editor atau backend tepercaya.

## 4. Catatan kondisi fitur

Perubahan ini mengganti autentikasi lokal ZonaGo dan PIN statis panel dengan Supabase Auth + pemeriksaan hak admin. Fitur sosial, chat, Bursa, dan isi panel Developer yang sekarang masih memakai data contoh/localStorage **belum dipindahkan ke tabel Supabase**. Login sudah berbasis akun server, tetapi sinkronisasi data lintas perangkat dan operasi moderasi server perlu tahap backend/RLS tersendiri.

## 5. Uji

1. Isi publishable/anon key di `supabase-config.js`.
2. Deploy ketiga file: dua HTML dan `supabase-config.js`.
3. Daftar akun di ZonaGo, konfirmasi email bila diminta, lalu login.
4. Beri akun tersebut hak `owner` menggunakan query SQL.
5. Buka Panel Developer dan login dengan akun yang sama.
6. Coba login dengan akun biasa; panel harus menolak dan mengeluarkan akun tersebut.
