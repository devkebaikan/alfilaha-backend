-- ─────────────────────────────────────────────────────────────────────────────
-- 007_tabel_jadwal.sql
-- Tabel activity_schedules, activity_tasks.
-- MariaDB 10.4+ — semua IF NOT EXISTS, idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS activity_schedules (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama_aktivitas VARCHAR(255) NOT NULL,
  kategori VARCHAR(100) NOT NULL DEFAULT 'Lainnya',
  deskripsi TEXT NULL,
  pola_perulangan ENUM('sekali','harian','mingguan','bulanan','berulang') NOT NULL DEFAULT 'mingguan',
  interval_hari INT NOT NULL DEFAULT 7,
  tanggal_mulai DATE NOT NULL,
  tanggal_selesai DATE NULL,
  penanggung_jawab INT NULL,
  status ENUM('aktif','nonaktif','selesai') NOT NULL DEFAULT 'aktif',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  kategori_id INT NULL,
  lokasi_id INT NULL,
  jam_mulai TIME NULL,
  jam_selesai TIME NULL,
  sub_kategori_id INT NULL,
  sub_kategori VARCHAR(255) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS status ENUM('aktif','nonaktif','selesai') NOT NULL DEFAULT 'aktif';
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS nama_aktivitas VARCHAR(255) NOT NULL DEFAULT '';
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS kategori VARCHAR(100) NOT NULL DEFAULT 'Lainnya';
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS deskripsi TEXT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS pola_perulangan ENUM('sekali','harian','mingguan','bulanan','berulang') NOT NULL DEFAULT 'mingguan';
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS interval_hari INT NOT NULL DEFAULT 7;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS tanggal_mulai DATE NOT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS tanggal_selesai DATE NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS penanggung_jawab INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS kategori_id INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS jam_mulai TIME NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS jam_selesai TIME NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS sub_kategori_id INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS sub_kategori VARCHAR(255) NULL;

CREATE TABLE IF NOT EXISTS activity_tasks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  schedule_id INT NOT NULL,
  santri_id INT NULL,
  nama_santri VARCHAR(255) NULL,
  tanggal_tugas DATE NOT NULL,
  status ENUM('pending','selesai','dilewati') NOT NULL DEFAULT 'pending',
  catatan TEXT NULL,
  foto_bukti VARCHAR(255) NULL,
  diselesaikan_at TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE activity_tasks ADD UNIQUE KEY IF NOT EXISTS uq_schedule_santri_tanggal (schedule_id, santri_id, tanggal_tugas);
