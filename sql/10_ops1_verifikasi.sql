-- ============================================================================
-- OPS-1: Verifikasi jumlah baris hasil backup & restore PostgreSQL
-- Jalankan pada database klinik dan klinik_restore untuk perbandingan
-- ============================================================================

SELECT 'spesialisasi' AS tabel, count(*) FROM spesialisasi
UNION ALL SELECT 'dokter', count(*) FROM dokter
UNION ALL SELECT 'pasien', count(*) FROM pasien
UNION ALL SELECT 'jadwal_praktik', count(*) FROM jadwal_praktik
UNION ALL SELECT 'janji_temu', count(*) FROM janji_temu
UNION ALL SELECT 'pembayaran', count(*) FROM pembayaran
UNION ALL SELECT 'artikel_kesehatan', count(*) FROM artikel_kesehatan;
