-- ─────────────────────────────────────────────────────────────────────────────
-- 002_tabel_santri.sql
-- Tabel pendaftar_santri, users, program_pendaftaran, programs, user_peran.
-- MariaDB 10.4+ — semua IF NOT EXISTS, idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS pendaftar_santri (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(255) NOT NULL,
  tempat_lahir VARCHAR(100) NOT NULL,
  tanggal_lahir DATE NOT NULL,
  jenis_kelamin ENUM('L','P') NOT NULL,
  alamat TEXT NOT NULL,
  no_wa VARCHAR(20) NOT NULL,
  email VARCHAR(255) NULL,
  username VARCHAR(100) NOT NULL,
  password VARCHAR(255) NOT NULL,
  status_pendaftaran ENUM('Menunggu Verifikasi','Diterima','Ditolak') DEFAULT 'Menunggu Verifikasi',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  program_id INT NULL,
  role ENUM('Santri','Petani','Guru') DEFAULT 'Santri',
  kelas VARCHAR(100) NULL,
  kamar VARCHAR(100) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Jika tabel sudah ada (bootstrap lama), pastikan kolom & index ada.
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS program_id INT NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS role ENUM('Santri','Petani','Guru') DEFAULT 'Santri';
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS kelas VARCHAR(100) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS kamar VARCHAR(100) NULL;
ALTER TABLE pendaftar_santri ADD UNIQUE KEY IF NOT EXISTS uq_pendaftar_username (username);

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama_lengkap VARCHAR(255) NOT NULL,
  username VARCHAR(100) NOT NULL,
  password VARCHAR(255) NOT NULL,
  role ENUM('santri','guru','petugas') NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  status ENUM('pending','approved','rejected') DEFAULT 'pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE users ADD COLUMN IF NOT EXISTS status ENUM('pending','approved','rejected') DEFAULT 'pending';
ALTER TABLE users ADD COLUMN IF NOT EXISTS nama_lengkap VARCHAR(255) NOT NULL DEFAULT '';
ALTER TABLE users ADD UNIQUE KEY IF NOT EXISTS uq_users_username (username);

CREATE TABLE IF NOT EXISTS program_pendaftaran (
  id INT AUTO_INCREMENT PRIMARY KEY,
  judul VARCHAR(255) NOT NULL,
  jenis ENUM('pesantren','event') NOT NULL,
  nama VARCHAR(255) NOT NULL,
  status ENUM('aktif','non_aktif') DEFAULT 'aktif',
  batas_akhir DATE NOT NULL,
  poster VARCHAR(255) NULL,
  keterangan TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS programs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  judul VARCHAR(255) NULL,
  jenis VARCHAR(100) NULL,
  nama VARCHAR(255) NULL,
  batas_akhir DATE NULL,
  keterangan TEXT NULL,
  poster VARCHAR(255) NULL,
  status VARCHAR(50) DEFAULT 'aktif',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS user_peran (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  peran ENUM('guru','santri','petugas') NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE user_peran ADD UNIQUE KEY IF NOT EXISTS uq_user_peran (user_id, peran);
