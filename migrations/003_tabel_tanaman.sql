-- ─────────────────────────────────────────────────────────────────────────────
-- 003_tabel_tanaman.sql
-- Tabel tanaman, log_perawatan, foto_perkembangan, master_aksi_tanaman.
-- MariaDB 10.4+ — semua IF NOT EXISTS, idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS tanaman (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(255) NOT NULL,
  jenis VARCHAR(100) NULL,
  lokasi VARCHAR(255) NULL,
  deskripsi TEXT NULL,
  gambar VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  kondisi VARCHAR(50) DEFAULT 'Sehat',
  usia VARCHAR(100) NULL,
  jadwal_siram VARCHAR(100) NULL,
  penanggung_jawab VARCHAR(255) NULL,
  kebutuhan_air VARCHAR(100) NULL,
  terakhir_dipupuk VARCHAR(100) NULL,
  jadwal_pupuk VARCHAR(100) NULL,
  jadwal_panen VARCHAR(100) NULL,
  lokasi_id INT NULL,
  nama_donatur VARCHAR(255) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Jika tabel tanaman sudah ada (bootstrap lama), pastikan kolom tambahan ada.
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS kondisi VARCHAR(50) DEFAULT 'Sehat';
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS usia VARCHAR(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS jadwal_siram VARCHAR(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS penanggung_jawab VARCHAR(255) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS kebutuhan_air VARCHAR(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS terakhir_dipupuk VARCHAR(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS jadwal_pupuk VARCHAR(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS jadwal_panen VARCHAR(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS nama_donatur VARCHAR(255) NULL;

CREATE TABLE IF NOT EXISTS log_perawatan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tanaman_id INT NOT NULL,
  santri_id INT NULL,
  role_perawat VARCHAR(50) NOT NULL DEFAULT '',
  jenis_tindakan VARCHAR(100) NOT NULL,
  waktu_tindakan TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  gambar VARCHAR(255) NULL,
  nama_perawat VARCHAR(100) NULL,
  jadwal_id INT NULL,
  laporan_singkat TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS nama_perawat VARCHAR(100) NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS role_perawat VARCHAR(50) NOT NULL DEFAULT '';
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS jadwal_id INT NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS laporan_singkat TEXT NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS gambar VARCHAR(255) NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS santri_id INT NULL;

CREATE TABLE IF NOT EXISTS foto_perkembangan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tanaman_id INT NOT NULL,
  santri_id INT NULL,
  petani_id INT NULL,
  gambar VARCHAR(255) NOT NULL,
  waktu_upload TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE foto_perkembangan ADD COLUMN IF NOT EXISTS santri_id INT NULL;
ALTER TABLE foto_perkembangan ADD COLUMN IF NOT EXISTS petani_id INT NULL;

CREATE TABLE IF NOT EXISTS master_aksi_tanaman (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tanaman_id INT NOT NULL,
  nama_aksi VARCHAR(255) NOT NULL,
  urutan INT NOT NULL DEFAULT 0,
  aktif TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE master_aksi_tanaman ADD UNIQUE KEY IF NOT EXISTS uq_master_aksi_tanaman (tanaman_id, nama_aksi);
