# DEPLOY — Alfilaha Backend

Panduan deploy untuk tim server. Backend ini adalah API Express + MariaDB.
Entry point produksi **wajib** `node server.js` (bukan `server-update.cjs`).

## Prasyarat Server

- **Node.js 18+** (diuji di Node 22) dan `npm`.
- **MariaDB 10.4+** (diuji di 10.4.32). Migrasi memakai sintaks MariaDB
  (`ADD COLUMN IF NOT EXISTS`, `GENERATED ... STORED`); **MySQL 8 belum tentu cocok**.
- **PM2** untuk menjaga proses tetap hidup (opsional tapi disarankan).
- Folder `uploads/` ada dan **writable** oleh user PM2.

## 1. Backup (WAJIB sebelum deploy)

```bash
cd /path/to/alfilaha-backend

# Backup database (password diminta interaktif; jangan tulis password di command)
mysqldump --single-transaction -h "$DB_HOST" -u "$DB_USER" -p "$DB_NAME" \
  > "backup_$(date +%F_%H%M).sql"

# Backup file upload (penting: upload bisa hilang jika folder dihapus)
tar czf "uploads_$(date +%F_%H%M).tar.gz" uploads/
```

Jika `.env` belum dimuat di shell, ambil variabelnya dulu:

```bash
set -a; . ./.env; set +a
```

## 2. Tarik Kode

Branch yang dipakai saat ini: **`perbaikan-migrasi`**. Ganti ke `main`
hanya jika perubahan sudah di-merge ke sana.

```bash
git fetch origin
git pull origin perbaikan-migrasi
```

Jangan jalankan `git clean -fdx` di folder ini — perintah itu akan menghapus
file upload runtime dan `.env`.

## 3. Install Dependency

```bash
npm ci
```

Gunakan `npm install` hanya jika `package-lock.json` tidak tersedia/berubah
secara manual. Tidak ada dependency baru pada rilis ini.

## 4. Siapkan / Periksa `.env`

Salin dari contoh bila belum ada, lalu isi nilainya:

```bash
cp .env.example .env   # hanya jika .env belum ada
chmod 600 .env
```

### Wajib ada

| Variabel | Keterangan |
|---|---|
| `DB_HOST` | Host MariaDB produksi |
| `DB_USER` | User database |
| `DB_PASSWORD` | Password database |
| `DB_NAME` | Nama database (mis. `db_alfilaha`) |
| `JWT_SECRET` | String acak panjang. **Server gagal start jika kosong.** |

### Wajib saat deploy pertama / saat membuat admin

| Variabel | Keterangan |
|---|---|
| `ADMIN_USERNAME` | Username admin yang dibuat/diupdate saat migrasi |
| `ADMIN_PASSWORD` | Minimal **8 karakter**. Dipakai membuat/meng-update admin |
| `ADMIN_NAMA` | Opsional, nama tampilan admin |
| `ADMIN_ROLE` | Opsional, default `Pemilik` |

Catatan: jika akun admin sudah ada, `ADMIN_PASSWORD` boleh dikosongkan
(password tidak diubah). Untuk deploy pertama, wajib diisi.

### Opsional

| Variabel | Default | Keterangan |
|---|---|---|
| `PORT` | `5000` | Port API |
| `ALLOWED_ORIGINS` | — | Origin CORS tambahan, dipisah koma |
| `ENABLE_TICKET_CRON` | nonaktif | Cron tiket harian (jadwal berulang) hanya aktif jika bernilai `1` atau `true` |
| `CLOUDINARY_CLOUD_NAME` | `wmywxouj` | Cloud name (bukan rahasia) |
| `CLOUDINARY_API_KEY` | — | Hanya untuk `scripts/migrate-images.js` |
| `CLOUDINARY_API_SECRET` | — | Hanya untuk `scripts/migrate-images.js` |
| `CLOUDINARY_UPLOAD_FOLDER` | `alfilaha` | Folder Cloudinary |

Upload utama **tidak** memakai Cloudinary; file disimpan lokal di `./uploads/`.
Jangan commit `.env` — file ini sudah masuk `.gitignore`.

## 5. Pastikan PM2 Menjalankan `server.js`

Cek konfigurasi proses yang ada:

```bash
pm2 describe alfilaha-be
```

Pastikan **script path** mengarah ke `server.js` di folder backend ini, **bukan**
`server-update.cjs`. Jika masih salah, buat ulang prosesnya:

```bash
pm2 delete alfilaha-be 2>/dev/null || true
cd /path/to/alfilaha-backend
pm2 start server.js --name alfilaha-be --update-env
pm2 save
```

`npm start` juga sudah diarahkan ke `node server.js`, jadi cara berikut valid:

```bash
pm2 start npm --name alfilaha-be -- start
```

Saat start, `server.js` menjalankan berurutan:

1. `migrate.js` — semua `migrations/*.sql` (idempotent).
2. `scripts/db-migrate.cjs` — migrasi legacy inline, seed layanan_usaha, admin dari `.env`.
3. `server-update.cjs` — server HTTP.

## 6. Restart & Cek Log

```bash
pm2 restart alfilaha-be --update-env
pm2 logs alfilaha-be --lines 80
```

Log yang harus terlihat:

- `[migrate] Selesai: X migrasi baru, Y dilewati.`
- `db:migrate completed`
- `🚀 Server Backend berjalan di http://localhost:5000`

Log yang **tidak boleh** muncul:

- `MODULE_NOT_FOUND`
- `Unknown column` / `Table ... doesn't exist`
- `[CORS] Origin ditolak: <domain produksi>`
- `JWT_SECRET wajib dikonfigurasi`

## 7. Uji Pasca-Deploy

```bash
# Health check
curl -s http://localhost:5000/api/health
curl -s http://localhost:5000/api/test

# Endpoint publik utama (harus 200)
for p in /api/paket /api/blogs /api/events /api/galeri /api/programs \
         /api/donasi /api/tanaman /api/ternak /api/kelas /api/layanan-usaha /api/lokasi; do
  printf '%-24s %s\n' "$p" "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:5000$p)"
done

# CORS preflight dari domain produksi (harus 204 + Access-Control-Allow-Origin)
curl -si -X OPTIONS http://localhost:5000/api/health \
  -H 'Origin: https://alfilaha.id' \
  -H 'Access-Control-Request-Method: GET' | head -20
```

Hasil yang diharapkan:

- `/api/health` → `{"status":"ok","database":"connected",...}`
- Semua endpoint publik → `200`
- `/api/reservasi` & endpoint admin → `401` bila tanpa token (bukan `404/500`)
- Origin produksi → `204` + header `Access-Control-Allow-Origin`
- Origin asing → ditolak tanpa stack trace

## 8. File Upload — Jangan Sampai Hilang

- File upload runtime disimpan di `uploads/` dan **di-ignore git** (`uploads/*`,
  hanya `.gitkeep` yang di-track).
- `git pull` tidak menghapus file upload baru yang tidak di-track.
- **Jangan** menghapus folder `uploads/` atau menjalankan `git clean -fdx`.
- Pastikan folder writable: `chown -R <user-pm2> uploads && chmod 755 uploads`.
- Simpan backup `uploads_*.tar.gz` dari langkah 1; restore jika server pindah.

## Checklist Deploy

- [ ] Backup database (`mysqldump`) dan folder `uploads/` selesai
- [ ] `git pull origin perbaikan-migrasi` (branch benar)
- [ ] `npm ci`
- [ ] `.env` produksi berisi `DB_*` dan `JWT_SECRET`; `ADMIN_*` diisi saat deploy pertama
- [ ] Server produksi MariaDB 10.4+
- [ ] PM2 menjalankan `node server.js` (bukan `server-update.cjs`)
- [ ] `pm2 restart alfilaha-be --update-env` berhasil
- [ ] Log menunjukkan migrasi selesai & server berjalan, tanpa error skema
- [ ] `curl /api/health` → 200 `database: connected`
- [ ] Endpoint publik utama → 200
- [ ] CORS domain produksi → 204 + ACAO; origin asing ditolak
- [ ] Folder `uploads/` ada, writable, dan tidak terhapus
- [ ] Login admin & dashboard berjalan normal

## Aturan Migrasi Ke Depan

**Setiap perubahan struktur database WAJIB lewat file baru di `migrations/`:**

```
migrations/
  001_tabel_publik.sql
  002_tabel_santri.sql
  ...
  010_jadwal_kelas_kolom_aktivitas.sql
  011_perbaikan_relasi_dan_status.sql
  012_lengkapi_kolom_tabel_lama.sql
  013_nama_migrasi_baru.sql   ← file baru
```

- Nomor urut mengikuti angka terakhir + 1.
- Semua statement harus idempotent (`IF NOT EXISTS`, `CREATE TABLE IF NOT EXISTS`).
- Jangan menaruh titik koma (`;`) di dalam komentar SQL — `migrate.js` memecah
  statement berdasarkan `;`.
- Kolom generated: pakai sintaks MariaDB `GENERATED ALWAYS AS (...) STORED` **tanpa** `NULL`.
- Jangan jalankan SQL manual via phpMyAdmin — semua lewat migrasi agar tercatat.
- Migrasi dijalankan otomatis oleh `server.js`; `npm run db:migrate` hanya untuk
  migrasi legacy bila perlu dijalankan terpisah.

## Catatan Keamanan

- Tidak ada JWT secret / password / API key yang di-hardcode di kode.
  `JWT_SECRET` dibaca dari `.env` dan server menolak start jika kosong.
- `server-update.js` (versi lama yang punya fallback JWT hardcoded) sudah dihapus.
- `.env`, `uploads/`, `db_alfilaha.sql`, dan `prompt-opencode.md` sudah masuk `.gitignore`.
- Jika secret pernah ter-commit/terekspos, **rotasi** `JWT_SECRET` dan kredensial DB.

## Endpoint Penting

| Endpoint | Method | Auth | Catatan |
|---|---|---|---|
| `/api/health` | GET | Tidak | Cek koneksi DB + migrasi terakhir |
| `/api/test` | GET | Tidak | Cek koneksi DB sederhana |
| `/api/notifikasi/masuk` | GET | Admin token | Count reservasi/appointment/pendaftar/tugas |
| `/api/admin/layanan-usaha` | GET/POST | Admin token | CRUD layanan usaha |
| `/api/admin/layanan-usaha/:id` | GET/PUT/DELETE | Admin token | Detail/ubah/hapus layanan |
| `/api/admin/layanan-usaha/:id/status` | PATCH | Admin token | Toggle draft/dipublikasikan |
| CORS | — | — | `ALLOWED_ORIGINS` untuk origin tambahan; `credentials: true` |
