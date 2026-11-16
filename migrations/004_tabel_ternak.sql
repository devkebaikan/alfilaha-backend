-- ─────────────────────────────────────────────────────────────────────────────
-- 004_tabel_ternak.sql
-- Tabel jenis_ternak, ternak, master_aksi_ternak, log_perawatan_ternak,
-- aktivitas_ternak.
-- Kolom identitas: nama_tampilan, nama_tampilan_key, lokasi_key,
-- dan unique key uq_ternak_identitas.
-- MariaDB 10.4+ — semua IF NOT EXISTS, idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS jenis_ternak (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  kategori ENUM('individu','kelompok') NOT NULL DEFAULT 'individu',
  keterangan TEXT NULL,
  aktif TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS ternak (
  id INT AUTO_INCREMENT PRIMARY KEY,
  jenis_ternak_id INT NOT NULL,
  nama_tampilan VARCHAR(255) NULL,
  total INT NOT NULL DEFAULT 0,
  total_mati INT NULL,
  lokasi_id INT NULL,
  foto VARCHAR(255) NULL,
  deskripsi TEXT NULL,
  status_publikasi ENUM('draft','dipublikasikan') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Jika tabel ternak sudah ada (bootstrap lama), pastikan semua kolom ada.
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS nama_tampilan VARCHAR(255) NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS total INT NOT NULL DEFAULT 0;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS total_mati INT NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS foto VARCHAR(255) NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS deskripsi TEXT NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS status_publikasi ENUM('draft','dipublikasikan') NOT NULL DEFAULT 'draft';
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

-- Kolom generated: MariaDB tidak mendukung "VARCHAR NULL GENERATED ALWAYS ...".
-- Solusi: buat kolom tanpa NULL (coalesce menjamin nilai tidak null).
-- Jika kolom sudah ada, ALTER akan error ER_DUP_FIELDNAME → ditangani aman di migrate.js.
ALTER TABLE ternak ADD COLUMN nama_tampilan_key
  VARCHAR(255)
  GENERATED ALWAYS AS (lcase(trim(coalesce(nama_tampilan,'')))) STORED;
ALTER TABLE ternak ADD COLUMN lokasi_key
  INT
  GENERATED ALWAYS AS (coalesce(lokasi_id,0)) STORED;

-- Unique key identitas ternak: (jenis_ternak_id, nama_tampilan_key, lokasi_key)
-- migrate.js mengecek data kembar SEBELUM eksekusi — jika ada kembar, hentikan.
ALTER TABLE ternak ADD UNIQUE KEY IF NOT EXISTS uq_ternak_identitas (jenis_ternak_id, nama_tampilan_key, lokasi_key);

CREATE TABLE IF NOT EXISTS master_aksi_ternak (
  id INT AUTO_INCREMENT PRIMARY KEY,
  jenis_ternak_id INT NOT NULL,
  nama_aksi VARCHAR(255) NOT NULL,
  sub_aksi VARCHAR(100) NULL,
  butuh_input_angka TINYINT(1) DEFAULT 0,
  label_input VARCHAR(255) NULL,
  urutan INT NOT NULL DEFAULT 0,
  aktif TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  sub_aksi_key VARCHAR(100) GENERATED ALWAYS AS (coalesce(sub_aksi,'')) STORED,
  batas_harian INT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Kolom generated sub_aksi_key: MariaDB tidak mendukung "VARCHAR NULL GENERATED ALWAYS ...".
ALTER TABLE master_aksi_ternak ADD COLUMN sub_aksi_key
  VARCHAR(100)
  GENERATED ALWAYS AS (coalesce(sub_aksi,'')) STORED;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS batas_harian INT NULL;
ALTER TABLE master_aksi_ternak ADD UNIQUE KEY IF NOT EXISTS uq_master_aksi_ternak (jenis_ternak_id, nama_aksi, sub_aksi_key);

CREATE TABLE IF NOT EXISTS log_perawatan_ternak (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ternak_id INT NOT NULL,
  master_aksi_id INT NOT NULL,
  jadwal_id INT NULL,
  aktivitas_id INT NULL,
  catatan TEXT NULL,
  foto VARCHAR(255) NULL,
  nilai_angka INT NULL,
  diinput_oleh INT NULL,
  nama_perawat VARCHAR(255) NULL,
  role_perawat VARCHAR(50) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS aktivitas_ternak (
  id INT AUTO_INCREMENT PRIMARY KEY,
  aktivitas_id INT NOT NULL,
  ternak_id INT NOT NULL,
  master_aksi_id INT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE aktivitas_ternak ADD UNIQUE KEY IF NOT EXISTS uq_aktivitas_ternak_aksi (aktivitas_id, ternak_id, master_aksi_id);
