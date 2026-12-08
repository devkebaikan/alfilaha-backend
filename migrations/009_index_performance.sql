-- ─────────────────────────────────────────────────────────────────────────────
-- 009_index_performance.sql
-- Index pendukung query — MariaDB 10.4+ CREATE INDEX IF NOT EXISTS.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE INDEX IF NOT EXISTS idx_log_perawatan_waktu ON log_perawatan (tanaman_id, waktu_tindakan);
CREATE INDEX IF NOT EXISTS idx_log_ternak_waktu ON log_perawatan_ternak (ternak_id, created_at);
CREATE INDEX IF NOT EXISTS idx_ternak_jenis ON ternak (jenis_ternak_id);
CREATE INDEX IF NOT EXISTS idx_ternak_lokasi ON ternak (lokasi_id);
CREATE INDEX IF NOT EXISTS idx_activity_schedules_status ON activity_schedules (status, tanggal_mulai);
CREATE INDEX IF NOT EXISTS idx_activity_tasks_schedule ON activity_tasks (schedule_id, tanggal_tugas);
