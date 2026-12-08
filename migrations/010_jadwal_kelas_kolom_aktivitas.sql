-- ─────────────────────────────────────────────────────────────────────────────
-- 010_jadwal_kelas_kolom_aktivitas.sql
-- `jadwal_kelas` dipakai kode sebagai pivot aktivitas ↔ kelas
-- (kolom aktivitas_id, kelas_id, aksi). Pada database baru, 006 membuat
-- bentuk lain (nama_aktivitas/hari NOT NULL) sehingga INSERT pivot gagal.
-- Migrasi ini menyamakan skema tanpa menghapus kolom lama.
-- MariaDB 10.4+ — idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS aktivitas_id INT NULL;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS aksi VARCHAR(50) NULL;

-- Kolom lama dari 006 tidak dipakai query — longgarkan agar INSERT pivot
-- (yang hanya mengisi aktivitas_id/kelas_id/aksi) tidak gagal NOT NULL.
ALTER TABLE jadwal_kelas MODIFY COLUMN nama_aktivitas VARCHAR(255) NULL;
ALTER TABLE jadwal_kelas MODIFY COLUMN hari ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NULL;

CREATE INDEX IF NOT EXISTS idx_jadwal_kelas_aktivitas ON jadwal_kelas (aktivitas_id);
