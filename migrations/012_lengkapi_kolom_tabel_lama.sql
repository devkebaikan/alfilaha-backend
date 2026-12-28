-- ─────────────────────────────────────────────────────────────────────────────
-- 012_lengkapi_kolom_tabel_lama.sql
-- CREATE TABLE IF NOT EXISTS tidak mengubah tabel yang sudah ada, sehingga
-- database lama bisa kekurangan kolom (contoh nyata: jenis_ternak.kategori,
-- membuat /api/ternak error 500). Migrasi ini melengkapi semua kolom yang
-- dipakai kode. Kolom yang sudah ada dilewati dan data lama tidak diubah.
-- Kolom tanpa nilai default ditambahkan sebagai NULL supaya aman bagi baris lama.
-- ─────────────────────────────────────────────────────────────────────────────

ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS santri_id INT NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS kelas_id INT NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS tanggal date NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS status enum('hadir','izin') NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS jawaban_sampai_selesai enum('ya','tidak') NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS foto varchar(255) NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS waktu_server timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS dikoreksi_oleh INT NULL;
ALTER TABLE absensi_santri ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS nama_aktivitas varchar(255) NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS kategori varchar(100) NOT NULL DEFAULT 'Lainnya';
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS pola_perulangan enum('sekali','harian','mingguan','bulanan','berulang') NOT NULL DEFAULT 'mingguan';
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS interval_hari INT NOT NULL DEFAULT 7;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS tanggal_mulai date NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS tanggal_selesai date NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS penanggung_jawab INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS status enum('aktif','nonaktif','selesai') NOT NULL DEFAULT 'aktif';
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS kategori_id INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS jam_mulai time NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS jam_selesai time NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS sub_kategori_id INT NULL;
ALTER TABLE activity_schedules ADD COLUMN IF NOT EXISTS sub_kategori varchar(255) NULL;

ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS schedule_id INT NULL;
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS santri_id INT NULL;
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS nama_santri varchar(255) NULL;
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS tanggal_tugas date NULL;
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS status enum('pending','selesai','dilewati') NOT NULL DEFAULT 'pending';
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS catatan text NULL;
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS foto_bukti varchar(255) NULL;
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS diselesaikan_at timestamp NULL;
ALTER TABLE activity_tasks ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE admin_users ADD COLUMN IF NOT EXISTS username varchar(50) NULL;
ALTER TABLE admin_users ADD COLUMN IF NOT EXISTS password varchar(255) NULL;
ALTER TABLE admin_users ADD COLUMN IF NOT EXISTS nama_lengkap varchar(100) NULL;
ALTER TABLE admin_users ADD COLUMN IF NOT EXISTS role varchar(50) NULL DEFAULT 'Petugas';

ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS kelas_id INT NULL;
ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS jenis enum('fgd','kunjungan','klasikal') NULL;
ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS tanggal date NULL;
ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS judul varchar(255) NULL;
ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS catatan text NULL;
ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS foto varchar(255) NULL;
ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE aktivitas_kelas ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE aktivitas_tanaman ADD COLUMN IF NOT EXISTS aktivitas_id INT NULL;
ALTER TABLE aktivitas_tanaman ADD COLUMN IF NOT EXISTS tanaman_id INT NULL;
ALTER TABLE aktivitas_tanaman ADD COLUMN IF NOT EXISTS aksi varchar(50) NULL;

ALTER TABLE aktivitas_ternak ADD COLUMN IF NOT EXISTS aktivitas_id INT NULL;
ALTER TABLE aktivitas_ternak ADD COLUMN IF NOT EXISTS ternak_id INT NULL;
ALTER TABLE aktivitas_ternak ADD COLUMN IF NOT EXISTS master_aksi_id INT NULL;

ALTER TABLE appointments ADD COLUMN IF NOT EXISTS name varchar(100) NULL;
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS number varchar(20) NULL;
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS email varchar(100) NULL;
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS address text NULL;
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS message text NULL;
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS status varchar(20) NULL DEFAULT 'Pending';
ALTER TABLE appointments ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE blogs ADD COLUMN IF NOT EXISTS title varchar(255) NULL;
ALTER TABLE blogs ADD COLUMN IF NOT EXISTS date varchar(255) NULL;
ALTER TABLE blogs ADD COLUMN IF NOT EXISTS excerpt text NULL;
ALTER TABLE blogs ADD COLUMN IF NOT EXISTS content longtext NULL;
ALTER TABLE blogs ADD COLUMN IF NOT EXISTS image varchar(255) NULL;

ALTER TABLE donasi ADD COLUMN IF NOT EXISTS judul varchar(255) NULL;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS gambar_url varchar(500) NULL;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS mitra_nama varchar(255) NULL;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS mitra_logo_url varchar(500) NULL;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS terkumpul decimal(15,2) NULL DEFAULT 0.00;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS target decimal(15,2) NULL;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS mata_uang varchar(10) NULL DEFAULT 'IDR';
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS link_donasi varchar(500) NULL;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS status enum('aktif','nonaktif') NULL DEFAULT 'aktif';
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE donasi ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE events ADD COLUMN IF NOT EXISTS title varchar(255) NULL;
ALTER TABLE events ADD COLUMN IF NOT EXISTS category varchar(100) NULL;
ALTER TABLE events ADD COLUMN IF NOT EXISTS date varchar(100) NULL;
ALTER TABLE events ADD COLUMN IF NOT EXISTS description text NULL;
ALTER TABLE events ADD COLUMN IF NOT EXISTS image varchar(255) NULL;

ALTER TABLE foto_perkembangan ADD COLUMN IF NOT EXISTS tanaman_id INT NULL;
ALTER TABLE foto_perkembangan ADD COLUMN IF NOT EXISTS santri_id INT NULL;
ALTER TABLE foto_perkembangan ADD COLUMN IF NOT EXISTS petani_id INT NULL;
ALTER TABLE foto_perkembangan ADD COLUMN IF NOT EXISTS gambar varchar(255) NULL;
ALTER TABLE foto_perkembangan ADD COLUMN IF NOT EXISTS waktu_upload timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE galeri ADD COLUMN IF NOT EXISTS title varchar(255) NULL;
ALTER TABLE galeri ADD COLUMN IF NOT EXISTS description text NULL;
ALTER TABLE galeri ADD COLUMN IF NOT EXISTS category varchar(100) NULL;
ALTER TABLE galeri ADD COLUMN IF NOT EXISTS image_url varchar(255) NULL;
ALTER TABLE galeri ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE inventaris ADD COLUMN IF NOT EXISTS nama_barang varchar(255) NULL;
ALTER TABLE inventaris ADD COLUMN IF NOT EXISTS tanggal_pengadaan date NULL;
ALTER TABLE inventaris ADD COLUMN IF NOT EXISTS lokasi_simpan varchar(255) NULL;
ALTER TABLE inventaris ADD COLUMN IF NOT EXISTS kondisi enum('baik','rusak ringan','rusak berat','hilang') NULL DEFAULT 'baik';
ALTER TABLE inventaris ADD COLUMN IF NOT EXISTS keterangan text NULL;
ALTER TABLE inventaris ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE inventaris ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS kelas_id INT NULL;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS nama_aktivitas varchar(255) NULL;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS hari enum('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NULL;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS jam_mulai time NULL;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS jam_selesai time NULL;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS status enum('aktif','nonaktif') NULL DEFAULT 'aktif';
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS aktivitas_id INT NULL;
ALTER TABLE jadwal_kelas ADD COLUMN IF NOT EXISTS aksi varchar(50) NULL;

ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS kelas_id INT NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS tahun_ajaran varchar(50) NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS hari enum('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS jam_mulai time NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS jam_selesai time NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS mapel varchar(150) NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS guru_id INT NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS guru_nama varchar(150) NULL;
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS pola_perulangan enum('sekali','setiap_hari','mingguan') NULL DEFAULT 'sekali';
ALTER TABLE jadwal_pelajaran ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE jenis_aktivitas_pendidikan ADD COLUMN IF NOT EXISTS nama varchar(100) NULL;
ALTER TABLE jenis_aktivitas_pendidikan ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE jenis_ternak ADD COLUMN IF NOT EXISTS nama varchar(100) NULL;
ALTER TABLE jenis_ternak ADD COLUMN IF NOT EXISTS kategori enum('individu','kelompok') NOT NULL DEFAULT 'individu';
ALTER TABLE jenis_ternak ADD COLUMN IF NOT EXISTS keterangan text NULL;
ALTER TABLE jenis_ternak ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 1;
ALTER TABLE jenis_ternak ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE kategori ADD COLUMN IF NOT EXISTS nama varchar(100) NULL;
ALTER TABLE kategori ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 1;
ALTER TABLE kategori ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE kegiatan_lokasi ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;
ALTER TABLE kegiatan_lokasi ADD COLUMN IF NOT EXISTS nama varchar(255) NULL;
ALTER TABLE kegiatan_lokasi ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 1;
ALTER TABLE kegiatan_lokasi ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE kelas ADD COLUMN IF NOT EXISTS nama varchar(255) NULL;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS tahun_ajaran varchar(100) NULL;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS wali_kelas varchar(255) NULL;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS foto varchar(255) NULL;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS status enum('draft','dipublikasikan') NULL DEFAULT 'draft';
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS jumlah_santri INT NOT NULL DEFAULT 0;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS nama_lokasi varchar(255) NULL;
ALTER TABLE kelas ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;

ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS jenis enum('eduwisata','kamping','studi_banding','olahraga','resto') NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS nama_instansi varchar(255) NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS jenis_rombongan varchar(100) NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS nama_pic varchar(150) NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS no_wa_pic varchar(30) NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS jumlah_peserta INT NOT NULL DEFAULT 0;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS jumlah_pendamping INT NOT NULL DEFAULT 0;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS tanggal_kunjungan date NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS jam_mulai time NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS jam_selesai time NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS status enum('baru','dikonfirmasi','berlangsung','selesai','batal') NOT NULL DEFAULT 'baru';
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS catat_biaya TINYINT(1) NOT NULL DEFAULT 0;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS total_biaya INT NULL DEFAULT 0;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS dp INT NULL DEFAULT 0;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS status_bayar enum('belum_bayar','dp','lunas') NULL DEFAULT 'belum_bayar';
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS catatan_internal text NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS data_khusus text NULL;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE kunjungan ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE kunjungan_foto ADD COLUMN IF NOT EXISTS kunjungan_id INT NULL;
ALTER TABLE kunjungan_foto ADD COLUMN IF NOT EXISTS path varchar(255) NULL;
ALTER TABLE kunjungan_foto ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE kunjungan_riwayat_status ADD COLUMN IF NOT EXISTS kunjungan_id INT NULL;
ALTER TABLE kunjungan_riwayat_status ADD COLUMN IF NOT EXISTS status varchar(30) NULL;
ALTER TABLE kunjungan_riwayat_status ADD COLUMN IF NOT EXISTS waktu timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE layanan ADD COLUMN IF NOT EXISTS title varchar(255) NULL;
ALTER TABLE layanan ADD COLUMN IF NOT EXISTS description text NULL;
ALTER TABLE layanan ADD COLUMN IF NOT EXISTS image varchar(255) NULL;
ALTER TABLE layanan ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS slug varchar(60) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS nama varchar(100) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS ringkasan varchar(200) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS foto varchar(255) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS judul_blok varchar(100) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS harga_mulai INT NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS satuan_harga varchar(40) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS label_tombol varchar(40) NOT NULL DEFAULT 'Ajukan kunjungan';
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS nomor_wa varchar(20) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS url_eksternal varchar(255) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS teks_tombol_eksternal varchar(40) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS status enum('draft','dipublikasikan') NOT NULL DEFAULT 'draft';
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS urutan INT NOT NULL DEFAULT 0;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS tanggal_kunjungan date NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS jumlah_peserta INT NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS paket_kegiatan text NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS usia_rombongan varchar(50) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS status_kunjungan varchar(30) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS catatan_admin text NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS tipe_layanan varchar(50) NULL;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE layanan_usaha ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE layanan_usaha_fasilitas ADD COLUMN IF NOT EXISTS layanan_id INT NULL;
ALTER TABLE layanan_usaha_fasilitas ADD COLUMN IF NOT EXISTS teks varchar(80) NULL;
ALTER TABLE layanan_usaha_fasilitas ADD COLUMN IF NOT EXISTS urutan INT NOT NULL DEFAULT 0;
ALTER TABLE layanan_usaha_fasilitas ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE layanan_usaha_item ADD COLUMN IF NOT EXISTS layanan_id INT NULL;
ALTER TABLE layanan_usaha_item ADD COLUMN IF NOT EXISTS nama varchar(150) NULL;
ALTER TABLE layanan_usaha_item ADD COLUMN IF NOT EXISTS keterangan varchar(100) NULL;
ALTER TABLE layanan_usaha_item ADD COLUMN IF NOT EXISTS urutan INT NOT NULL DEFAULT 0;
ALTER TABLE layanan_usaha_item ADD COLUMN IF NOT EXISTS ekosistem_tipe varchar(40) NULL;
ALTER TABLE layanan_usaha_item ADD COLUMN IF NOT EXISTS ekosistem_id INT NULL;
ALTER TABLE layanan_usaha_item ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS tanaman_id INT NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS santri_id INT NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS role_perawat varchar(50) NOT NULL DEFAULT '';
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS jenis_tindakan varchar(100) NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS waktu_tindakan timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS gambar varchar(255) NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS nama_perawat varchar(100) NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS jadwal_id INT NULL;
ALTER TABLE log_perawatan ADD COLUMN IF NOT EXISTS laporan_singkat text NULL;

ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS ternak_id INT NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS master_aksi_id INT NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS jadwal_id INT NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS aktivitas_id INT NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS catatan text NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS foto varchar(255) NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS nilai_angka INT NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS diinput_oleh INT NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS nama_perawat varchar(255) NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS role_perawat varchar(50) NULL;
ALTER TABLE log_perawatan_ternak ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE lokasi ADD COLUMN IF NOT EXISTS nama varchar(100) NULL;
ALTER TABLE lokasi ADD COLUMN IF NOT EXISTS keterangan text NULL;
ALTER TABLE lokasi ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 1;
ALTER TABLE lokasi ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE master_aksi_tanaman ADD COLUMN IF NOT EXISTS tanaman_id INT NULL;
ALTER TABLE master_aksi_tanaman ADD COLUMN IF NOT EXISTS nama_aksi varchar(255) NULL;
ALTER TABLE master_aksi_tanaman ADD COLUMN IF NOT EXISTS urutan INT NOT NULL DEFAULT 0;
ALTER TABLE master_aksi_tanaman ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 1;
ALTER TABLE master_aksi_tanaman ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS jenis_ternak_id INT NULL;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS nama_aksi varchar(255) NULL;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS sub_aksi varchar(100) NULL;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS butuh_input_angka TINYINT(1) NULL DEFAULT 0;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS label_input varchar(255) NULL;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS urutan INT NOT NULL DEFAULT 0;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 1;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE master_aksi_ternak ADD COLUMN IF NOT EXISTS batas_harian INT NULL;

ALTER TABLE paket_wisata ADD COLUMN IF NOT EXISTS nama_paket varchar(100) NULL;
ALTER TABLE paket_wisata ADD COLUMN IF NOT EXISTS harga varchar(50) NULL;
ALTER TABLE paket_wisata ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE paket_wisata ADD COLUMN IF NOT EXISTS gambar varchar(255) NULL;

ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS nama varchar(255) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS tempat_lahir varchar(100) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS tanggal_lahir date NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS jenis_kelamin enum('L','P') NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS alamat text NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS no_wa varchar(20) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS email varchar(255) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS username varchar(100) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS password varchar(255) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS status_pendaftaran enum('Menunggu Verifikasi','Diterima','Ditolak') NULL DEFAULT 'Menunggu Verifikasi';
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS program_id INT NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS role enum('Santri','Petani','Guru') NULL DEFAULT 'Santri';
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS kelas varchar(100) NULL;
ALTER TABLE pendaftar_santri ADD COLUMN IF NOT EXISTS kamar varchar(100) NULL;

ALTER TABLE penempatan_santri ADD COLUMN IF NOT EXISTS santri_id INT NULL;
ALTER TABLE penempatan_santri ADD COLUMN IF NOT EXISTS kelas_id INT NULL;
ALTER TABLE penempatan_santri ADD COLUMN IF NOT EXISTS tahun_ajaran varchar(50) NULL;
ALTER TABLE penempatan_santri ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS judul varchar(255) NULL;
ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS jenis enum('pesantren','event') NULL;
ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS nama varchar(255) NULL;
ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS status enum('aktif','non_aktif') NULL DEFAULT 'aktif';
ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS batas_akhir date NULL;
ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS poster varchar(255) NULL;
ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS keterangan text NULL;
ALTER TABLE program_pendaftaran ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS nama varchar(100) NULL;
ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS whatsapp varchar(20) NULL;
ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS email varchar(100) NULL;
ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS instansi varchar(100) NULL;
ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS tanggal varchar(50) NULL;
ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS jumlah varchar(100) NULL;
ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS pesan text NULL;
ALTER TABLE reservasi ADD COLUMN IF NOT EXISTS status varchar(20) NULL DEFAULT 'Pending';

ALTER TABLE sub_kategori ADD COLUMN IF NOT EXISTS kategori_id INT NULL;
ALTER TABLE sub_kategori ADD COLUMN IF NOT EXISTS nama varchar(255) NULL;
ALTER TABLE sub_kategori ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 1;
ALTER TABLE sub_kategori ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE tahun_ajaran ADD COLUMN IF NOT EXISTS tahun varchar(20) NULL;
ALTER TABLE tahun_ajaran ADD COLUMN IF NOT EXISTS aktif TINYINT(1) NULL DEFAULT 0;
ALTER TABLE tahun_ajaran ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE tahun_ajaran ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS nama varchar(255) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS jenis varchar(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS lokasi varchar(255) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS gambar varchar(255) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS kondisi varchar(50) NULL DEFAULT 'Sehat';
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS usia varchar(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS jadwal_siram varchar(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS penanggung_jawab varchar(255) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS kebutuhan_air varchar(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS terakhir_dipupuk varchar(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS jadwal_pupuk varchar(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS jadwal_panen varchar(100) NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;
ALTER TABLE tanaman ADD COLUMN IF NOT EXISTS nama_donatur varchar(255) NULL;

ALTER TABLE ternak ADD COLUMN IF NOT EXISTS jenis_ternak_id INT NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS nama_tampilan varchar(255) NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS total INT NOT NULL DEFAULT 0;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS total_mati INT NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS lokasi_id INT NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS foto varchar(255) NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS deskripsi text NULL;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS status_publikasi enum('draft','dipublikasikan') NOT NULL DEFAULT 'draft';
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE ternak ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

ALTER TABLE users ADD COLUMN IF NOT EXISTS nama_lengkap varchar(255) NULL;
ALTER TABLE users ADD COLUMN IF NOT EXISTS username varchar(100) NULL;
ALTER TABLE users ADD COLUMN IF NOT EXISTS password varchar(255) NULL;
ALTER TABLE users ADD COLUMN IF NOT EXISTS role enum('santri','guru','petugas') NULL;
ALTER TABLE users ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS updated_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;
ALTER TABLE users ADD COLUMN IF NOT EXISTS status enum('pending','approved','rejected','nonaktif') NULL DEFAULT 'pending';

ALTER TABLE user_peran ADD COLUMN IF NOT EXISTS user_id INT NULL;
ALTER TABLE user_peran ADD COLUMN IF NOT EXISTS peran enum('guru','santri','petugas') NULL;
ALTER TABLE user_peran ADD COLUMN IF NOT EXISTS created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP;
