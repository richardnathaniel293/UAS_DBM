-- =====================================================================
-- 04_pg7_dummy.sql  —  PG-7: Bukti performa dengan >= 1.000.000 baris janji_temu
-- Jalankan setelah 03_pg2_transaksi.sql. Aktifkan \timing on di psql.
-- =====================================================================

-- ---------- (1) Isi ±1,07 juta baris dummy ----------
-- Tiap baris mengikuti jadwal dokternya (tanggal jatuh di hari praktik, id_jadwal cocok
-- dengan dokter, jadi FK gabungan dan uq_slot_aktif tidak dilanggar).
-- Sebaran tidak seragam:
--   dokter : 300 + 65*id_dokter baris per jadwal (dokter 1 ±1.100, dokter 100 ±20.400)
--   tanggal: dimulai 2023-01-02 (Senin), dokter dengan bobot besar mencapai tanggal lebih jauh
--   status : 85% selesai, 12% batal, 3% dipesan
INSERT INTO janji_temu (id_pasien, id_dokter, id_jadwal, tanggal, jam_slot, status)
SELECT 1 + floor(random()*10000)::int,
       j.id_dokter, j.id_jadwal,
       date '2023-01-02' + (j.hari - 1) + 7 * (n / 16),
       j.jam_mulai + (n % 16) * interval '30 minutes',
       CASE WHEN x.r < 0.85 THEN 'selesai' WHEN x.r < 0.97 THEN 'batal' ELSE 'dipesan' END
FROM jadwal_praktik j
CROSS JOIN LATERAL generate_series(0, 299 + 65 * j.id_dokter) n
CROSS JOIN LATERAL (SELECT random() AS r) x;

ANALYZE janji_temu;

-- ---------- (2) Bukti jumlah dan sebaran ----------
SELECT count(*) AS total_baris FROM janji_temu;                       -- ± 1.074.751

SELECT status, count(*) FROM janji_temu GROUP BY status ORDER BY 2 DESC;

SELECT min(c) AS janji_dokter_min, max(c) AS janji_dokter_max
FROM (SELECT count(*) c FROM janji_temu GROUP BY id_dokter) t;

SELECT min(tanggal), max(tanggal) FROM janji_temu;

-- Query selektif harus < 1% baris
SELECT count(*) FILTER (WHERE id_pasien = 4242) AS hasil,
       round(100.0 * count(*) FILTER (WHERE id_pasien = 4242) / count(*), 4) AS persen
FROM janji_temu;                                                      -- ± 100 baris, ± 0,01 %

-- ---------- (3) SEBELUM indeks: jalankan 2x, screenshot yang ke-2 ----------
-- (jangan filter status: uq_slot_aktif bisa ikut terpakai)
EXPLAIN (ANALYZE)
SELECT id_janji, id_dokter, tanggal, jam_slot, status
FROM janji_temu WHERE id_pasien = 4242;

-- ---------- (4) Buat indeks ----------
CREATE INDEX idx_janji_pasien ON janji_temu (id_pasien);

-- ---------- (5) SESUDAH indeks: jalankan 2x, screenshot yang ke-2 ----------
EXPLAIN (ANALYZE)
SELECT id_janji, id_dokter, tanggal, jam_slot, status
FROM janji_temu WHERE id_pasien = 4242;

-- Yang dibandingkan di laporan:
--   sebelum : (Parallel) Seq Scan, "Rows Removed by Filter" ± 1 juta, Execution Time besar
--   sesudah : Bitmap Index Scan / Index Scan on idx_janji_pasien, Execution Time jauh lebih kecil
--   run kedua dipakai karena run pertama masih cold cache
