# DEPLOY — Alfilaha Backend

## Langkah Deploy (untuk tim server)

1. **Backup database produksi**
   ```bash
   mysqldump -u DB_USER -p db_alfilaha > backup_$(date +%Y%m%d).sql
   ```

2. **Tarik kode terbaru**
   ```bash
   cd /path/to/alfilaha-backend
   git pull origin main
   ```

3. **Install dependency (hanya jika `package.json` berubah)**
   ```bash
   npm install
   ```

4. **Cek `.env`**
   Pastikan semua variabel di bawah sudah ada. Variabel baru yang ditambahkan:
   - `ALLOWED_ORIGINS` — origin CORS tambahan (comma-separated), opsional.
     Default sudah termasuk `https://alfilaha.id` dan `https://www.alfilaha.id`.

   ```
   DB_HOST
   DB_USER
   DB_PASSWORD
   DB_NAME
   PORT
   JWT_SECRET
   ENABLE_TICKET_CRON
   ALLOWED_ORIGINS   (opsional)
   CLOUDINARY_CLOUD_NAME   (hanya jika pakai Cloudinary)
   CLOUDINARY_API_KEY
   CLOUDINARY_API_SECRET
   CLOUDINARY_UPLOAD_FOLDER
   ```

5. **Restart backend (migrasi otomatis berjalan saat start)**
   ```bash
   pm2 restart alfilaha-be
   ```
   Saat start, `server.js` otomatis menjalankan:
   - `migrate.js` — semua file di `migrations/*.sql` (idempotent)
   - `scripts/db-migrate.cjs` — migrasi legacy + seed admin

6. **Cek log**
   ```bash
   pm2 logs alfilaha-be --lines 50
   ```
   Cari baris `[migrate] Selesai: X migrasi baru, Y dilewati.` dan `🚀 Server Backend berjalan`.

7. **Verifikasi health check**
   ```bash
   curl http://localhost:5000/api/health
   ```
   Harusnya: `{"status":"ok","database":"connected",...}`

## Checklist Tes Pasca-Deploy

- [ ] Buka panel admin → login (user `admin`)
- [ ] Buka dashboard — tidak ada "Gagal memuat data object (500)"
- [ ] Buka halaman Tanaman → daftar tampil normal
- [ ] Tambah 1 tanaman baru → sukses, data tampil di daftar
- [ ] Buka halaman Ternak → daftar tampil normal
- [ ] Tambah 1 ternak baru → sukses
- [ ] Buka halaman Inventaris → daftar tampil normal
- [ ] Cek console browser — tidak ada error 404/500 di network tab
- [ ] Buka halaman publik (galeri, blog, events) → normal
- [ ] `curl http://localhost:5000/api/health` → 200

## Aturan Ke Depan

**Setiap perubahan struktur database WAJIB lewat file baru di `migrations/`:**

```
migrations/
  001_tabel_publik.sql
  002_tabel_santri.sql
  ...
  010_nama_migrasi_baru.sql   ← file baru
```

- Nomor urut mengikuti angka terakhir + 1.
- Semua statement harus idempotent (`IF NOT EXISTS`, `CREATE TABLE IF NOT EXISTS`).
- Kolom generated: pakai sintaks MariaDB `GENERATED ALWAYS AS (...) STORED` **tanpa** `NULL`.
- Jangan jalankan SQL manual via phpMyAdmin — semua lewat migrasi agar terkomit ke git.
- Jika ada data kembar saat membuat unique key, migrasi akan GAGAL dengan pesan jelas.
  Perbaiki data terlebih dahulu, lalu restart backend.

## Endpoint yang Ditambahkan / Diubah (untuk koordinasi frontend)

| Endpoint | Method | Auth | Catatan |
|---|---|---|---|
| `/api/health` | GET | Tidak | Cek koneksi DB + migrasi terakhir |
| `/api/notifikasi/masuk` | GET | Admin token | Endpoint baru — count reservasi/appointment/pendaftar/tugas |
| `/api/inventaris` | GET | Admin token | Daftar inventaris |
| `/api/inventaris` | POST | Admin token | Tambah inventaris |
| CORS | — | — | `ALLOWED_ORIGINS` env var untuk origin tambahan; `credentials: true` ditambahkan |
