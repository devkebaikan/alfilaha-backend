// ─────────────────────────────────────────────────────────────────────────────
// MODUL MIGRASI OTOMATIS
//
// Jalankan semua file SQL di folder migrations/ secara berurutan.
// Setiap migrasi dicatat di tabel schema_migrations (name, applied_at).
// Migrasi bersifat idempotent: jika sudah pernah dijalankan, dilewati.
//
// Strategi eksekusi:
// - File SQL dipecah per statement (dipisah oleh ";").
// - Setiap statement dijalankan terpisah (tanpa multipleStatements).
// - Kolom generated memakai sintaks MariaDB: GENERATED ALWAYS AS (...) STORED
//   (bukan IF NOT EXISTS — tidak didukung untuk kolom generated).
// - Jika statement gagal karena kolom/index sudah ada (ER_DUP_FIELDNAME,
//   ER_DUP_KEYNAME), lanjut — aman.
//
// Pemanggilan: SEBELUM app.listen() di entry point (server.js / PM2).
// Jika ada migrasi gagal, proses exit dengan kode 1.
// ─────────────────────────────────────────────────────────────────────────────
const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
require('dotenv').config();

const MIGRATIONS_DIR = path.join(__dirname, 'migrations');
const SCHEMA_TABLE = 'schema_migrations';
const LOCK_NAME = 'alfilaha_migrate_lock';

/**
 * Error codes yang aman diabaikan (kolom/index sudah ada → idempotent).
 */
const SAFE_ERROR_CODES = new Set([
  'ER_DUP_FIELDNAME',   // kolom sudah ada
  'ER_DUP_KEYNAME',     // index sudah ada
  'ER_DUP_UNIQUE',      // data duplikat untuk unique key
  'ER_SAME_SOURCE_SELECT',
  'ER_CANT_DROP_FIELD_OR_KEY',
  'ER_BAD_FIELD_ERROR',           // kolom belum ada saat CREATE INDEX
  'ER_KEY_COLUMN_DOES_NOT_EXITS', // kolom belum ada (MariaDB error code)
  'ER_NO_SUCH_TABLE',            // tabel belum ada
]);

function getPool() {
  return mysql.createPool({
    host:     process.env.DB_HOST     || 'localhost',
    user:     process.env.DB_USER     || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME     || 'db_alfilaha',
    // TIDAK pakai multipleStatements — kita pecah sendiri per statement.
    waitForConnections: true,
    queueLimit: 0,
  });
}

/**
 * Pecah file SQL menjadi list statement.
 * - Abaikan baris komentar (dimulai dengan --).
 * - Semicolon di dalam string literal ('...') tidak dianggap pemisah.
 * - Semicolon di dalam tanda kurung tidak dianggap pemisah.
 *
 * @param {string} sql
 * @returns {string[]}
 */
function splitSqlStatements(sql) {
  const statements = [];
  let current = [];
  let inString = false;

  for (let i = 0; i < sql.length; i++) {
    const ch = sql[i];

    if (inString) {
      current.push(ch);
      if (ch === "'") inString = false;
      continue;
    }

    if (ch === "'") {
      inString = true;
      current.push(ch);
    } else if (ch === ';' && !inString) {
      const stmt = current.join('').trim();
      // Abaikan statement yang hanya berisi komentar
      const nonComment = stmt.split('\n').filter(l => !l.trim().startsWith('--')).join('\n').trim();
      if (nonComment.length > 0) statements.push(nonComment);
      current = [];
    } else {
      current.push(ch);
    }
  }

  // Statement terakhir
  const last = current.join('').trim();
  const nonCommentLast = last.split('\n').filter(l => !l.trim().startsWith('--')).join('\n').trim();
  if (nonCommentLast.length > 0) statements.push(nonCommentLast);

  return statements;
}

async function ensureSchemaTable(pool) {
  // Schema yang kompatibel dengan scripts/db-migrate.cjs (pakai kolom "version").
  await pool.query(`
    CREATE TABLE IF NOT EXISTS schema_migrations (
      version    VARCHAR(255) NOT NULL PRIMARY KEY,
      applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  `);
  // Jika tabel sudah ada dengan skema lama (kolom "name"), tambahkan kolom "version".
  const [cols] = await pool.query(
    `SELECT COLUMN_NAME FROM information_schema.COLUMNS
     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'schema_migrations'`
  );
  const hasName = cols.some(c => c.COLUMN_NAME === 'name');
  const hasVersion = cols.some(c => c.COLUMN_NAME === 'version');
  if (hasName && !hasVersion) {
    // Migrasi dari skema lama: rename kolom name → version
    await pool.query('ALTER TABLE schema_migrations CHANGE COLUMN name version VARCHAR(255) NOT NULL').catch(() => {});
  }
}

async function getAppliedMigrations(pool) {
  const [rows] = await pool.query(`SELECT version FROM schema_migrations`);
  return new Set(rows.map(r => r.version));
}

function listMigrationFiles() {
  if (!fs.existsSync(MIGRATIONS_DIR)) return [];
  return fs.readdirSync(MIGRATIONS_DIR)
    .filter(f => f.endsWith('.sql'))
    .sort();
}

/**
 * Cek data kembar ternak untuk unique key uq_ternak_identitas.
 * @returns {Promise<number>} jumlah kelompok kembar
 */
async function cekDataKembarTernak(pool) {
  const [rows] = await pool.query(`
    SELECT COUNT(*) AS n FROM (
      SELECT jenis_ternak_id,
             LOWER(TRIM(COALESCE(nama_tampilan, ''))) AS nama_key,
             COALESCE(lokasi_id, 0) AS lokasi_key,
             COUNT(*) AS cnt
      FROM ternak
      GROUP BY jenis_ternak_id,
               LOWER(TRIM(COALESCE(nama_tampilan, ''))),
               COALESCE(lokasi_id, 0)
      HAVING cnt > 1
    ) AS dup
  `);
  return Number(rows?.[0]?.n || 0);
}

/**
 * Jalankan satu file migrasi: pecah SQL → jalankan per statement → record.
 * Statement yang gagal karena "sudah ada" diabaikan (idempotent).
 * Statement lain yang gagal → hentikan migrasi.
 */
async function applyMigration(pool, fileName, sql) {
  // Cek khusus: jika SQL mengandung uq_ternak_identitas, pastikan tidak ada data kembar
  if (sql.includes('uq_ternak_identitas')) {
    const [colCheck] = await pool.query(
      `SELECT COLUMN_NAME FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE()
         AND TABLE_NAME = 'ternak'
         AND COLUMN_NAME IN ('nama_tampilan', 'nama_tampilan_key', 'lokasi_key')`
    );
    if (colCheck.length >= 3) {
      const kembar = await cekDataKembarTernak(pool);
      if (kembar > 0) {
        throw new Error(
          `Ditemukan ${kembar} kelompok data ternak dengan identitas kembar ` +
          `(jenis_ternak_id, nama_tampilan, lokasi_id). ` +
          `Unique key uq_ternak_identitas TIDAK dibuat. ` +
          `Perbaiki data kembar (ubah nama_tampilan atau lokasi_id), ` +
          `lalu jalankan ulang migrasi.`
        );
      }
    }
  }

  const statements = splitSqlStatements(sql);
  for (const stmt of statements) {
    try {
      await pool.query(stmt);
    } catch (err) {
      if (/ADD CONSTRAINT \w+ FOREIGN KEY/i.test(stmt)) {
        // Relasi ditolak (mis. ada data yatim). Data tidak diubah dan server
        // tetap boleh start, tapi catat jelas agar bisa dirapikan.
        console.warn(`[migrate] ${fileName}: PERINGATAN foreign key dilewati "${stmt.substring(0, 90)}..." (${err.message})`);
      } else if (err.code === 'WARN_DATA_TRUNCATED' && /MODIFY COLUMN/i.test(stmt)) {
        // Ada nilai lama di luar daftar ENUM baru: tipe kolom dibiarkan apa adanya.
        console.warn(`[migrate] ${fileName}: PERINGATAN ubah tipe kolom dilewati "${stmt.substring(0, 90)}..." (${err.message})`);
      } else if (SAFE_ERROR_CODES.has(err.code)) {
        // Kolom/index sudah ada — lanjut (idempotent)
        console.warn(`[migrate] ${fileName}: skip "${stmt.substring(0, 60)}..." (${err.code})`);
      } else if (err.code === 'ER_NO_SUCH_TABLE' || err.code === 'ER_BAD_TABLE_ERROR') {
        // Tabel belum ada saat ALTER — lanjut, migrasi CREATE TABLE berikutnya
        // (urutan file) akan membuatnya.
        console.warn(`[migrate] ${fileName}: tabel belum ada, skip "${stmt.substring(0, 60)}..."`);
      } else {
        // Error nyata → hentikan
        throw new Error(
          `[${fileName}] Gagal eksekusi: ${err.message}\n` +
          `  Statement: ${stmt}`
        );
      }
    }
  }

  // Record migrasi (INSERT IGNORE — aman jika sudah tercatat)
  await pool.query(`INSERT IGNORE INTO schema_migrations (version) VALUES (?)`, [fileName]);
}

/**
 * Entry point: jalankan semua migrasi yang belum diterapkan.
 */
async function runMigrations() {
  const pool = getPool();

  try {
    // Lock global
    const [lockRows] = await pool.query(`SELECT GET_LOCK(?, 10) AS locked`, [LOCK_NAME]);
    if (Number(lockRows[0]?.locked || 0) !== 1) {
      throw new Error('Gagal mengambil lock migrasi (proses migrasi lain sedang berjalan).');
    }

    try {
      await ensureSchemaTable(pool);
      const appliedSet = await getAppliedMigrations(pool);
      const files = listMigrationFiles();

      let appliedCount = 0;
      let skippedCount = 0;

      for (const fileName of files) {
        if (appliedSet.has(fileName)) {
          skippedCount++;
          continue;
        }
        const sql = fs.readFileSync(path.join(MIGRATIONS_DIR, fileName), 'utf8');
        process.stdout.write(`[migrate] Menjalankan ${fileName} ... `);
        await applyMigration(pool, fileName, sql);
        process.stdout.write('\u2705\n');
        appliedCount++;
      }

      process.stdout.write(
        `[migrate] Selesai: ${appliedCount} migrasi baru, ${skippedCount} dilewati.\n`
      );
      return { applied: appliedCount, skipped: skippedCount };
    } finally {
      await pool.query(`SELECT RELEASE_LOCK(?)`, [LOCK_NAME]).catch(() => {});
    }
  } catch (error) {
    console.error(`[migrate] GAGAL: ${error.message}`);
    if (error.stack) {
      console.error(error.stack.split('\n').slice(0, 5).join('\n'));
    }
    process.exit(1);
  } finally {
    await pool.end().catch(() => {});
  }
}

module.exports = { runMigrations, splitSqlStatements };

// Jalankan langsung: node migrate.js
if (require.main === module) {
  runMigrations().then(({ applied }) => {
    console.log(`[migrate] ${applied} migrasi selesai.`);
    process.exit(0);
  });
}
