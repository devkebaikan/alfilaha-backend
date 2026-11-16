-- ─────────────────────────────────────────────────────────────────────────────
-- 006_tabel_aktivitas.sql
-- Tabel aktivitas: kategori, sub_kategori, lokasi, kegiatan_lokasi,
-- aktivitas_kegiatan, aktivitas_kelas, aktivitas_santri, aktivitas_tanaman,
-- jenis_aktivitas_pendidikan, admin_users, jadwal_kelas.
-- MariaDB 10.4+ — semua IF NOT EXISTS, idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS kategori (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  aktif TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE kategori ADD UNIQUE KEY IF NOT EXISTS uq_kategori_nama (nama);

CREATE TABLE IF NOT EXISTS sub_kategori (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kategori_id INT NOT NULL,
  nama VARCHAR(255) NOT NULL,
  aktif TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE sub_kategori ADD UNIQUE KEY IF NOT EXISTS uq_sub_kategori_nama (kategori_id, nama);

CREATE TABLE IF NOT EXISTS lokasi (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  keterangan TEXT NULL,
  aktif TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE lokasi ADD UNIQUE KEY IF NOT EXISTS uq_lokasi_nama (nama);

CREATE TABLE IF NOT EXISTS kegiatan_lokasi (
  id INT AUTO_INCREMENT PRIMARY KEY,
  lokasi_id INT NOT NULL,
  nama VARCHAR(255) NOT NULL,
  aktif TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  nama_lower VARCHAR(255) GENERATED ALWAYS AS (lcase(trim(nama))) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Kolom generated nama_lower: MariaDB tidak mendukung "VARCHAR NULL GENERATED ALWAYS ...".
-- Solusi: buat kolom tanpa NULL (lcase+trim+nama menjamin nilai tidak null untuk nama yang ada).
ALTER TABLE kegiatan_lokasi ADD COLUMN nama_lower
  VARCHAR(255) GENERATED ALWAYS AS (lcase(trim(nama))) STORED;
ALTER TABLE kegiatan_lokasi ADD UNIQUE KEY IF NOT EXISTS uq_kegiatan_lokasi_nama (lokasi_id, nama_lower);

CREATE TABLE IF NOT EXISTS jenis_aktivitas_pendidikan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE jenis_aktivitas_pendidikan ADD UNIQUE KEY IF NOT EXISTS uq_jenis_aktivitas_nama (nama);

CREATE TABLE IF NOT EXISTS aktivitas_kegiatan (
  aktivitas_id INT NOT NULL,
  kegiatan_id INT NOT NULL,
  PRIMARY KEY (aktivitas_id, kegiatan_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS aktivitas_kelas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kelas_id INT NOT NULL,
  jenis ENUM('fgd','kunjungan','klasikal') NOT NULL,
  tanggal DATE NOT NULL,
  judul VARCHAR(255) NOT NULL,
  catatan TEXT NULL,
  foto VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS aktivitas_santri (
  aktivitas_id INT NOT NULL,
  santri_id INT NOT NULL,
  PRIMARY KEY (aktivitas_id, santri_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS aktivitas_tanaman (
  id INT AUTO_INCREMENT PRIMARY KEY,
  aktivitas_id INT NOT NULL,
  tanaman_id INT NOT NULL,
  aksi VARCHAR(50) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE aktivitas_tanaman ADD COLUMN IF NOT EXISTS id INT AUTO_INCREMENT PRIMARY KEY;
ALTER TABLE aktivitas_tanaman ADD COLUMN IF NOT EXISTS aksi VARCHAR(50) NULL;
ALTER TABLE aktivitas_tanaman ADD UNIQUE KEY IF NOT EXISTS uq_aktivitas_tanaman_aksi (aktivitas_id, tanaman_id, aksi);

CREATE TABLE IF NOT EXISTS admin_users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL,
  password VARCHAR(255) NOT NULL,
  nama_lengkap VARCHAR(100) NULL,
  role VARCHAR(50) DEFAULT 'Petugas'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE admin_users ADD COLUMN IF NOT EXISTS nama_lengkap VARCHAR(100) NULL;
ALTER TABLE admin_users ADD COLUMN IF NOT EXISTS role VARCHAR(50) DEFAULT 'Petugas';
ALTER TABLE admin_users ADD UNIQUE KEY IF NOT EXISTS uq_admin_username (username);

CREATE TABLE IF NOT EXISTS jadwal_kelas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kelas_id INT NOT NULL,
  nama_aktivitas VARCHAR(255) NOT NULL,
  hari ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NOT NULL,
  jam_mulai TIME NULL,
  jam_selesai TIME NULL,
  status ENUM('aktif','nonaktif') DEFAULT 'aktif',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
