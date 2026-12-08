-- ─────────────────────────────────────────────────────────────────────────────
-- 008_tabel_kunjungan_layanan.sql
-- Tabel layanan, layanan_usaha, layanan_usaha_item, layanan_usaha_fasilitas,
-- kunjungan, kunjungan_riwayat_status, kunjungan_foto.
-- MariaDB 10.4+ — semua IF NOT EXISTS, idempotent.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS layanan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT NULL,
  image VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS layanan_usaha (
  id INT AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(60) NOT NULL,
  nama VARCHAR(100) NOT NULL,
  ringkasan VARCHAR(200) NULL,
  deskripsi TEXT NULL,
  foto VARCHAR(255) NULL,
  judul_blok VARCHAR(100) NULL,
  harga_mulai INT NULL,
  satuan_harga VARCHAR(40) NULL,
  label_tombol VARCHAR(40) NOT NULL DEFAULT 'Ajukan kunjungan',
  nomor_wa VARCHAR(20) NULL,
  url_eksternal VARCHAR(255) NULL,
  teks_tombol_eksternal VARCHAR(40) NULL,
  status ENUM('draft','dipublikasikan') NOT NULL DEFAULT 'draft',
  urutan INT NOT NULL DEFAULT 0,
  tanggal_kunjungan DATE NULL,
  jumlah_peserta INT NULL,
  paket_kegiatan TEXT NULL,
  usia_rombongan VARCHAR(50) NULL,
  status_kunjungan VARCHAR(30) NULL,
  catatan_admin TEXT NULL,
  tipe_layanan VARCHAR(50) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS tanggal_kunjungan DATE NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS jumlah_peserta INT NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS paket_kegiatan TEXT NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS usia_rombongan VARCHAR(50) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS status_kunjungan VARCHAR(30) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS catatan_admin TEXT NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS tipe_layanan VARCHAR(50) NULL;

CREATE TABLE IF NOT EXISTS layanan_usaha_item (
  id INT AUTO_INCREMENT PRIMARY KEY,
  layanan_id INT NOT NULL,
  nama VARCHAR(150) NOT NULL,
  keterangan VARCHAR(100) NULL,
  urutan INT NOT NULL DEFAULT 0,
  ekosistem_tipe VARCHAR(40) NULL,
  ekosistem_id INT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS layanan_usaha_fasilitas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  layanan_id INT NOT NULL,
  teks VARCHAR(80) NOT NULL,
  urutan INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS kunjungan (
  id INT AUTO_INCREMENT PRIMARY KEY,
  jenis ENUM('eduwisata','kamping','studi_banding','olahraga','resto') NOT NULL,
  nama_instansi VARCHAR(255) NOT NULL,
  jenis_rombongan VARCHAR(100) NULL,
  nama_pic VARCHAR(150) NOT NULL,
  no_wa_pic VARCHAR(30) NOT NULL,
  jumlah_peserta INT NOT NULL DEFAULT 0,
  jumlah_pendamping INT NOT NULL DEFAULT 0,
  tanggal_kunjungan DATE NOT NULL,
  jam_mulai TIME NULL,
  jam_selesai TIME NULL,
  status ENUM('baru','dikonfirmasi','berlangsung','selesai','batal') NOT NULL DEFAULT 'baru',
  catat_biaya TINYINT(1) NOT NULL DEFAULT 0,
  total_biaya INT DEFAULT 0,
  dp INT DEFAULT 0,
  status_bayar ENUM('belum_bayar','dp','lunas') DEFAULT 'belum_bayar',
  catatan_internal TEXT NULL,
  data_khusus TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS kunjungan_riwayat_status (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kunjungan_id INT NOT NULL,
  status VARCHAR(30) NOT NULL,
  waktu TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS kunjungan_foto (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kunjungan_id INT NOT NULL,
  path VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
