-- ─────────────────────────────────────────────────────────────────────────────
-- 005_tabel_kelas.sql
-- Tabel tahun_ajaran, kelas, penempatan_santri, jadwal_pelajaran,
-- absensi_santri, riwayat_kelas.
-- MariaDB 10.4+ — semua IF NOT EXISTS, idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS tahun_ajaran (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tahun VARCHAR(20) NOT NULL,
  aktif TINYINT(1) DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE tahun_ajaran ADD UNIQUE KEY IF NOT EXISTS uq_tahun_ajaran (tahun);

CREATE TABLE IF NOT EXISTS kelas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(255) NOT NULL,
  tahun_ajaran VARCHAR(100) NULL,
  wali_kelas VARCHAR(255) NULL,
  deskripsi TEXT NULL,
  foto VARCHAR(255) NULL,
  status ENUM('draft','dipublikasikan') DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  jumlah_santri INT NOT NULL DEFAULT 0,
  nama_lokasi VARCHAR(255) NULL,
  lokasi_id INT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE kelas ADD COLUMN IF NOT EXISTS jumlah_santri INT NOT NULL DEFAULT 0;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS nama_lokasi VARCHAR(255) NULL;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;

CREATE TABLE IF NOT EXISTS penempatan_santri (
  id INT AUTO_INCREMENT PRIMARY KEY,
  santri_id INT NOT NULL,
  kelas_id INT NOT NULL,
  tahun_ajaran VARCHAR(50) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE penempatan_santri ADD UNIQUE KEY IF NOT EXISTS uq_penempatan (santri_id, kelas_id, tahun_ajaran);

CREATE TABLE IF NOT EXISTS jadwal_pelajaran (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kelas_id INT NOT NULL,
  tahun_ajaran VARCHAR(50) NULL,
  hari ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NOT NULL,
  jam_mulai TIME NOT NULL,
  jam_selesai TIME NOT NULL,
  mapel VARCHAR(150) NOT NULL,
  guru_id INT NULL,
  guru_nama VARCHAR(150) NULL,
  pola_perulangan ENUM('sekali','setiap_hari','mingguan') DEFAULT 'sekali',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS guru_nama VARCHAR(150) NULL;

CREATE TABLE IF NOT EXISTS absensi_santri (
  id INT AUTO_INCREMENT PRIMARY KEY,
  santri_id INT NOT NULL,
  kelas_id INT NOT NULL,
  tanggal DATE NOT NULL,
  status ENUM('hadir','izin') NOT NULL,
  jawaban_sampai_selesai ENUM('ya','tidak') NULL,
  foto VARCHAR(255) NULL,
  deskripsi TEXT NULL,
  waktu_server TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  dikoreksi_oleh INT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE absensi_santri ADD UNIQUE KEY IF NOT EXISTS uq_abs (santri_id, kelas_id, tanggal);

CREATE TABLE IF NOT EXISTS riwayat_kelas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kelas_id INT NOT NULL,
  tanggal DATE NOT NULL,
  mapel VARCHAR(150) NULL,
  catatan TEXT NULL,
  foto VARCHAR(255) NULL,
  dibatalkan TINYINT(1) DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
