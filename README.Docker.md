# Panduan Menjalankan Laundry Station dengan Docker

Setup Docker ini mencakup:
- **web** (`nginx:1.27-alpine`) di port `8080`
- **app** (`php:8.3-fpm-alpine`) dengan ekstensi Laravel & WebPush (`pdo_mysql`, `bcmath`, `gmp`, `intl`, `zip`, `opcache`, `pcntl`)
- **scheduler** (`php artisan schedule:work`) untuk otomatisasi antrean & mesin setiap menit
- **queue** (`php artisan queue:work`) untuk pemrosesan antrean job database
- **db** (`mysql:8.0`) di port host `3307` (tidak bentrok dengan MySQL Laragon di `3306`)
- **mailpit** (`axllent/mailpit`) untuk pratinjau email lokal di `http://localhost:8025`

## 1. Persiapan Awal

Pastikan **Docker Desktop** sudah terinstal dan sedang berjalan.

File `.env.docker` sudah disiapkan dari `.env.docker.example`.
- Jika ingin memakai **Mailpit** (pengujian email lokal): langsung pakai konfigurasi default lalu buka `http://localhost:8025`.
- Jika ingin memakai **SMTP Gmail asli**: ubah nilai `MAIL_*` di `.env.docker` (`MAIL_MAILER=smtp`, `MAIL_SCHEME=smtp`, `MAIL_HOST=smtp.gmail.com`, `MAIL_PORT=587`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM_ADDRESS`).

## 2. Build & Jalankan Container

```bash
docker compose up -d --build
```

Migrasi database akan berjalan otomatis saat container `app` pertama kali menyala.

## 3. Isi Data Awal (Seeder) untuk Database Baru

Jika menjalankan database Docker yang masih kosong dan belum memiliki data Owner/Layanan/Mesin:

```bash
docker compose exec app php artisan db:seed --force
```

## 4. Akses Aplikasi

- **Aplikasi Web:** `http://localhost:8080`
- **Mailpit (Cek Email Lokal):** `http://localhost:8025`
- **MySQL (dari host):** host `127.0.0.1`, port `3307`, database `laundrystation`, user `laundrystation`, password `laundrystation_secret`

## 5. Perintah Penting Lainnya

- Lihat status container:
  ```bash
  docker compose ps
  ```
- Lihat log aplikasi / scheduler:
  ```bash
  docker compose logs -f app scheduler
  ```
- Hentikan semua container (data database tetap aman di volume):
  ```bash
  docker compose down
  ```
- Hentikan dan hapus volume database (reset total database Docker):
  ```bash
  docker compose down -v
  ```

## 6. Deploy melalui Portainer

Workflow GitHub Actions di `.github/workflows/docker-build.yml` membangun image `app` dan `web`, lalu menerbitkannya ke GitHub Container Registry (GHCR) saat ada push ke branch `master` atau tag `v*`. Pull request hanya menjalankan build tanpa menerbitkan image.

1. Pastikan workflow memiliki izin **Read and write permissions** untuk package di repository (**Settings → Actions → General → Workflow permissions**).
2. Di Portainer, buat Stack dari Git repository ini dan pilih file Compose `compose.portainer.yaml`.
3. Isi environment variables Stack berikut:
   - `APP_KEY`: kunci Laravel, misalnya hasil `php artisan key:generate --show`.
   - `APP_URL`: URL publik aplikasi, misalnya `https://laundry.example.com`.
   - `DB_PASSWORD` dan `DB_ROOT_PASSWORD`: password database yang kuat.
   - `APP_PORT` (opsional, default `8080`) dan `IMAGE_TAG` (opsional, default `latest`).
   - Jika memakai SMTP, isi `MAIL_MAILER=smtp`, `MAIL_SCHEME`, `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, dan `MAIL_FROM_ADDRESS`.
4. Jika package GHCR masih private, tambahkan kredensial registry GHCR di Portainer; atau ubah visibilitas package menjadi public.
5. Deploy stack. Setelah workflow menerbitkan image baru, gunakan **Pull and redeploy** di Portainer agar tag `latest` ditarik ulang. Migrasi database berjalan otomatis saat container `app` mulai.

Volume `db_data` dan `app_storage` menyimpan data database dan file aplikasi secara persisten.
