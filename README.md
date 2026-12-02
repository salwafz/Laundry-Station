# Laundry Station

Sistem Informasi Manajemen Laundry berbasis web untuk mengelola layanan **Reguler (Drop Off)** dan **Self Service (Coin)**, antrean digital, pemantauan mesin cuci & pengering, sistem loyalitas **Stamp & Reward**, notifikasi web push, hingga laporan transaksi.

---

## Fitur Utama

### 1. Multi-Role & Keamanan Akun
- **Owner (`owner`):** Dashboard analitik & grafik pendapatan 7 hari, manajemen pelanggan, karyawan/kasir & owner tambahan, layanan, mesin & laporan kendala, antrean, transaksi, laporan (CSV/Excel & cetak PDF), log aktivitas, pengaturan sistem, serta profil & verifikasi email.
- **Pegawai / Kasir (`cashier`):** Input transaksi pelanggan langsung, verifikasi & konfirmasi pembayaran tunai/reward, pengelolaan antrean mesin, monitoring & pelaporan kendala mesin, serta riwayat transaksi.
- **Customer (`customer`):** Pemesanan layanan laundry, pemantauan antrean digital & ketersediaan mesin, riwayat pesanan, pengumpulan stamp & penukaran voucher **Self Service Cuci Saja gratis**, serta pengelolaan profil.

### 2. Verifikasi Email, Undangan Pegawai & Reset Password
- **Customer baru:** Registrasi wajib verifikasi link email sebelum dapat login.
- **Pegawai baru:** Dibuat oleh Owner → sistem mengirim email undangan → pegawai membuat password pribadi & memverifikasi email melalui link undangan sebelum login.
- **Owner tambahan:** Dibuat oleh Owner yang berwenang → wajib verifikasi email sebelum dapat login.
- **Owner pertama & akun lama:** Tetap dapat login tanpa blokir verifikasi ulang; Owner pertama dianjurkan memperbarui dan memverifikasi email aktif pada menu **Profil & Verifikasi**.
- **Lupa Password:** Customer, Pegawai, dan Owner dapat mereset password melalui link reset password yang dikirim ke email.

### 3. Otomatisasi Antrean, Mesin & Reward
- **Otomatisasi Antrean (`QueueAutomationService`):** Menjalankan timer penggunaan mesin (`wash_duration` / `dry_duration`), melewati antrean yang tidak dikonfirmasi melewati batas waktu (`queue_grace_period`), dan mengalokasikan mesin kosong secara otomatis setiap menit melalui Laravel Scheduler.
- **Stamp & Reward (`StampRewardService`):** Pelanggan memperoleh maksimal **1 stamp per hari (WIB)** dari transaksi selesai berbayar (bukan transaksi voucher gratis) dan dapat menukar stamp sesuai ambang batas pengaturan sistem (`stamp_reward_threshold`, default `10`) menjadi saldo cuci gratis.
- **Notifikasi & Web Push:** Notifikasi dalam aplikasi dan browser push notification menggunakan `minishlink/web-push` (VAPID).

---

## Teknologi yang Digunakan

- **Backend:** PHP `^8.2`, Laravel `^12.0`
- **Frontend:** Blade Templates, Tailwind CSS `v4`, Vite `v7`
- **Database:** MySQL (`8.0` pada Docker / Laragon)
- **Web Push:** `minishlink/web-push` `^11.0`
- **Containerization:** Docker & Docker Compose (Nginx, PHP-FPM 8.3 Alpine, MySQL 8.0, Scheduler, Queue Worker, Mailpit)

---

## Cara Menjalankan Project

### Opsi A — Menggunakan Docker (Direkomendasikan)

Prasyarat: **Docker Desktop** sudah terinstal dan berjalan. Panduan detail tersedia di [README.Docker.md](README.Docker.md).

1. Pastikan file `.env.docker` tersedia (jika belum ada, salin dari contoh):
   ```bash
   cp .env.docker.example .env.docker
   ```
   *(Jika menyalin baru dari `.env.docker.example`, isi `APP_KEY` setelah container menyala atau sebelum build.)*

2. Build dan jalankan seluruh container:
   ```bash
   docker compose up -d --build
   ```
   Migrasi database akan berjalan otomatis saat container `app` menyala.

3. Untuk database baru yang masih kosong, jalankan seeder data awal:
   ```bash
   docker compose exec app php artisan db:seed --force
   ```

4. Akses layanan:
   - **Aplikasi Web:** `http://localhost:8080`
   - **Mailpit (Pratinjau Email Lokal):** `http://localhost:8025`
   - **MySQL Host Port:** `127.0.0.1:3307` (`database: laundrystation`, `user: laundrystation`, `password: laundrystation_secret`)

---

### Opsi B — Lokal Tanpa Docker (Laragon / PHP & Node.js)

Prasyarat: PHP `>= 8.2`, Composer, Node.js & npm, dan MySQL.

1. Instal dependensi & build aset frontend:
   ```bash
   composer install
   npm install
   npm run build
   ```
2. Salin `.env.example` menjadi `.env` (jika belum ada), lalu sesuaikan konfigurasi `DB_*` dan `MAIL_*`:
   ```bash
   cp .env.example .env
   php artisan key:generate
   ```
3. Jalankan migrasi dan seeder:
   ```bash
   php artisan migrate
   php artisan db:seed
   ```
4. Jalankan server, queue worker, dan scheduler:
   ```bash
   php artisan serve
   php artisan queue:work
   php artisan schedule:work
   ```
   Akses aplikasi di `http://127.0.0.1:8000`.

---

## Data Awal Seeder (`DatabaseSeeder`)

Menjalankan `php artisan db:seed` mengisi data awal berikut:
- **Owner Pertama:** username `owner`, password `OwnerLS2026!`, email awal `owner@laundrystation.local` *(disarankan segera diperbarui ke email aktif & diverifikasi melalui menu Profil & Verifikasi)*.
- **Layanan (`ServiceSeeder`):** 5 layanan Self Service (Coin) dan 7 layanan Reguler (Drop Off).
- **Mesin (`MachineSeeder`):** 4 mesin cuci (`WC-01` s.d. `WC-04`) dan 3 mesin pengering (`PG-01` s.d. `PG-03`).
- **Pengaturan Sistem (`SystemSettingSeeder`):** durasi cuci/pengering (`30` menit), batas konfirmasi antrean (`5` menit), batas berat koin/paket (`8` kg), ambang stamp (`10` stamp), dan pembayaran tunai.

---

## Konfigurasi Email (SMTP)

- **Di Docker (default):** Email otomatis diarahkan ke **Mailpit** (`MAIL_HOST=mailpit`, `MAIL_PORT=1025`) sehingga seluruh email verifikasi, undangan pegawai, dan reset password dapat dilihat di `http://localhost:8025`.
- **SMTP Asli (misalnya Gmail App Password):** Ubah bagian `MAIL_*` di `.env` atau `.env.docker`:
  ```env
  MAIL_MAILER=smtp
  MAIL_SCHEME=smtp
  MAIL_HOST=smtp.gmail.com
  MAIL_PORT=587
  MAIL_USERNAME=emailkamu@gmail.com
  MAIL_PASSWORD="app_password_tanpa_spasi"
  MAIL_FROM_ADDRESS="emailkamu@gmail.com"
  MAIL_FROM_NAME="${APP_NAME}"
  ```
  Setelah mengubah konfigurasi env, jalankan `php artisan config:clear` (atau `docker compose restart app scheduler queue`).

---

## Pengujian

Pengujian fitur verifikasi email, undangan pegawai, hak akses owner tambahan, preservasi akun lama, dan reset password dapat dijalankan dengan:

```bash
php artisan test tests/Feature/AuthEmailVerificationAndPasswordResetTest.php
```

## Fitur Utama

- **Autentikasi Pengguna:** Registrasi dan login untuk pelanggan maupun admin.
- **Layanan Laundry:** Mendukung layanan laundry reguler dan laundry koin.
- **Manajemen Transaksi:** Mengelola pencatatan dan riwayat transaksi.
- **Manajemen Antrean:** Mengatur antrean pelanggan laundry.
- **Monitoring Mesin:** Memantau kondisi dan ketersediaan mesin cuci serta pengering.
- **Status Laundry:** Menampilkan perkembangan proses pengerjaan laundry.
- **Stamp & Reward:** Mengelola stempel dan penukaran reward pelanggan.
- **Laporan Operasional:** Menyediakan informasi transaksi dan aktivitas laundry.

## Teknologi

- PHP
- Laravel 12
- MySQL 8.4
- HTML, CSS, dan JavaScript

## Jenis Pengguna

- **Owner:** Mengelola data dan aktivitas operasional laundry.
-  **Kasir:** Mengkonfirmasi pembayaran dan transaksi serta update status.
- **Pelanggan:** Mengakses layanan, melakukan pemesanan, melihat antrean, dan memantau status laundry.
