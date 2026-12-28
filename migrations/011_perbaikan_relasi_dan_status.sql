-- ─────────────────────────────────────────────────────────────────────────────
-- 011_perbaikan_relasi_dan_status.sql
-- 1. users.status menerima 'nonaktif' (dipakai PATCH /api/admin/users/:id/status).
-- 2. layanan_usaha.slug unik, supaya seed tidak menggandakan data tiap restart.
--    Slug kembar yang telanjur ada diberi akhiran id, tidak ada data yang dihapus.
-- 3. Item dan fasilitas layanan menunjuk ke layanan_usaha (di database lama
--    masih menunjuk ke layanan_usaha_lama sehingga INSERT gagal).
-- 4. Foreign key yang diandalkan kode (hapus induk, anak ikut terhapus) tetapi
--    belum ada di database yang dibuat dari migrasi 001-010.
-- Foreign key yang ditolak karena ada data yatim hanya dicatat sebagai
-- peringatan oleh migrate.js, server tetap bisa start.
-- ─────────────────────────────────────────────────────────────────────────────

ALTER TABLE users MODIFY COLUMN status ENUM('pending','approved','rejected','nonaktif') DEFAULT 'pending';

UPDATE layanan_usaha a JOIN layanan_usaha b ON a.slug = b.slug AND a.id > b.id
  SET a.slug = CONCAT(LEFT(a.slug, 48), '-', a.id);
ALTER TABLE layanan_usaha ADD UNIQUE KEY IF NOT EXISTS slug (slug);

ALTER TABLE layanan_usaha_item DROP FOREIGN KEY IF EXISTS layanan_usaha_item_ibfk_1;
ALTER TABLE layanan_usaha_item ADD CONSTRAINT layanan_usaha_item_ibfk_1 FOREIGN KEY (layanan_id) REFERENCES layanan_usaha (id) ON DELETE CASCADE;
ALTER TABLE layanan_usaha_fasilitas DROP FOREIGN KEY IF EXISTS layanan_usaha_fasilitas_ibfk_1;
ALTER TABLE layanan_usaha_fasilitas ADD CONSTRAINT layanan_usaha_fasilitas_ibfk_1 FOREIGN KEY (layanan_id) REFERENCES layanan_usaha (id) ON DELETE CASCADE;
ALTER TABLE activity_tasks DROP FOREIGN KEY IF EXISTS activity_tasks_ibfk_1;
ALTER TABLE activity_tasks ADD CONSTRAINT activity_tasks_ibfk_1 FOREIGN KEY (schedule_id) REFERENCES activity_schedules (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_kegiatan DROP FOREIGN KEY IF EXISTS aktivitas_kegiatan_ibfk_1;
ALTER TABLE aktivitas_kegiatan ADD CONSTRAINT aktivitas_kegiatan_ibfk_1 FOREIGN KEY (aktivitas_id) REFERENCES activity_schedules (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_santri DROP FOREIGN KEY IF EXISTS aktivitas_santri_ibfk_1;
ALTER TABLE aktivitas_santri ADD CONSTRAINT aktivitas_santri_ibfk_1 FOREIGN KEY (aktivitas_id) REFERENCES activity_schedules (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_tanaman DROP FOREIGN KEY IF EXISTS aktivitas_tanaman_ibfk_1;
ALTER TABLE aktivitas_tanaman ADD CONSTRAINT aktivitas_tanaman_ibfk_1 FOREIGN KEY (aktivitas_id) REFERENCES activity_schedules (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_tanaman DROP FOREIGN KEY IF EXISTS aktivitas_tanaman_ibfk_2;
ALTER TABLE aktivitas_tanaman ADD CONSTRAINT aktivitas_tanaman_ibfk_2 FOREIGN KEY (tanaman_id) REFERENCES tanaman (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_ternak DROP FOREIGN KEY IF EXISTS aktivitas_ternak_ibfk_1;
ALTER TABLE aktivitas_ternak ADD CONSTRAINT aktivitas_ternak_ibfk_1 FOREIGN KEY (aktivitas_id) REFERENCES activity_schedules (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_ternak DROP FOREIGN KEY IF EXISTS aktivitas_ternak_ibfk_2;
ALTER TABLE aktivitas_ternak ADD CONSTRAINT aktivitas_ternak_ibfk_2 FOREIGN KEY (ternak_id) REFERENCES ternak (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_ternak DROP FOREIGN KEY IF EXISTS aktivitas_ternak_ibfk_3;
ALTER TABLE aktivitas_ternak ADD CONSTRAINT aktivitas_ternak_ibfk_3 FOREIGN KEY (master_aksi_id) REFERENCES master_aksi_ternak (id) ON DELETE CASCADE;
ALTER TABLE jadwal_kelas DROP FOREIGN KEY IF EXISTS fk_jadwal_kelas_aktivitas;
ALTER TABLE jadwal_kelas ADD CONSTRAINT fk_jadwal_kelas_aktivitas FOREIGN KEY (aktivitas_id) REFERENCES activity_schedules (id) ON DELETE CASCADE;
ALTER TABLE jadwal_kelas DROP FOREIGN KEY IF EXISTS fk_jadwal_kelas_kelas;
ALTER TABLE jadwal_kelas ADD CONSTRAINT fk_jadwal_kelas_kelas FOREIGN KEY (kelas_id) REFERENCES kelas (id) ON DELETE CASCADE;
ALTER TABLE aktivitas_kelas DROP FOREIGN KEY IF EXISTS fk_aktivitas_kelas_kelas;
ALTER TABLE aktivitas_kelas ADD CONSTRAINT fk_aktivitas_kelas_kelas FOREIGN KEY (kelas_id) REFERENCES kelas (id) ON DELETE CASCADE;
ALTER TABLE jadwal_pelajaran DROP FOREIGN KEY IF EXISTS fk_jadwal_kelas;
ALTER TABLE jadwal_pelajaran ADD CONSTRAINT fk_jadwal_kelas FOREIGN KEY (kelas_id) REFERENCES kelas (id) ON DELETE CASCADE;
ALTER TABLE jadwal_pelajaran DROP FOREIGN KEY IF EXISTS fk_jadwal_guru;
ALTER TABLE jadwal_pelajaran ADD CONSTRAINT fk_jadwal_guru FOREIGN KEY (guru_id) REFERENCES users (id) ON DELETE SET NULL;
ALTER TABLE penempatan_santri DROP FOREIGN KEY IF EXISTS fk_penempatan_kelas;
ALTER TABLE penempatan_santri ADD CONSTRAINT fk_penempatan_kelas FOREIGN KEY (kelas_id) REFERENCES kelas (id) ON DELETE CASCADE;
ALTER TABLE penempatan_santri DROP FOREIGN KEY IF EXISTS fk_penempatan_santri;
ALTER TABLE penempatan_santri ADD CONSTRAINT fk_penempatan_santri FOREIGN KEY (santri_id) REFERENCES pendaftar_santri (id) ON DELETE CASCADE;
ALTER TABLE absensi_santri DROP FOREIGN KEY IF EXISTS fk_abs_kelas;
ALTER TABLE absensi_santri ADD CONSTRAINT fk_abs_kelas FOREIGN KEY (kelas_id) REFERENCES kelas (id) ON DELETE CASCADE;
ALTER TABLE absensi_santri DROP FOREIGN KEY IF EXISTS fk_abs_santri;
ALTER TABLE absensi_santri ADD CONSTRAINT fk_abs_santri FOREIGN KEY (santri_id) REFERENCES pendaftar_santri (id) ON DELETE CASCADE;
ALTER TABLE log_perawatan DROP FOREIGN KEY IF EXISTS log_perawatan_ibfk_1;
ALTER TABLE log_perawatan ADD CONSTRAINT log_perawatan_ibfk_1 FOREIGN KEY (tanaman_id) REFERENCES tanaman (id) ON DELETE CASCADE;
ALTER TABLE log_perawatan DROP FOREIGN KEY IF EXISTS fk_log_perawatan_jadwal;
ALTER TABLE log_perawatan ADD CONSTRAINT fk_log_perawatan_jadwal FOREIGN KEY (jadwal_id) REFERENCES activity_schedules (id) ON DELETE SET NULL;
ALTER TABLE log_perawatan_ternak DROP FOREIGN KEY IF EXISTS log_perawatan_ternak_ibfk_1;
ALTER TABLE log_perawatan_ternak ADD CONSTRAINT log_perawatan_ternak_ibfk_1 FOREIGN KEY (ternak_id) REFERENCES ternak (id) ON DELETE CASCADE;
ALTER TABLE log_perawatan_ternak DROP FOREIGN KEY IF EXISTS log_perawatan_ternak_ibfk_2;
ALTER TABLE log_perawatan_ternak ADD CONSTRAINT log_perawatan_ternak_ibfk_2 FOREIGN KEY (master_aksi_id) REFERENCES master_aksi_ternak (id) ON DELETE CASCADE;
ALTER TABLE master_aksi_tanaman DROP FOREIGN KEY IF EXISTS master_aksi_tanaman_ibfk_1;
ALTER TABLE master_aksi_tanaman ADD CONSTRAINT master_aksi_tanaman_ibfk_1 FOREIGN KEY (tanaman_id) REFERENCES tanaman (id) ON DELETE CASCADE;
ALTER TABLE kunjungan_foto DROP FOREIGN KEY IF EXISTS kunjungan_foto_ibfk_1;
ALTER TABLE kunjungan_foto ADD CONSTRAINT kunjungan_foto_ibfk_1 FOREIGN KEY (kunjungan_id) REFERENCES kunjungan (id) ON DELETE CASCADE;
ALTER TABLE kunjungan_riwayat_status DROP FOREIGN KEY IF EXISTS kunjungan_riwayat_status_ibfk_1;
ALTER TABLE kunjungan_riwayat_status ADD CONSTRAINT kunjungan_riwayat_status_ibfk_1 FOREIGN KEY (kunjungan_id) REFERENCES kunjungan (id) ON DELETE CASCADE;
ALTER TABLE user_peran DROP FOREIGN KEY IF EXISTS user_peran_ibfk_1;
ALTER TABLE user_peran ADD CONSTRAINT user_peran_ibfk_1 FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE;
