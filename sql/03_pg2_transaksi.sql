-- =====================================================================
-- 03_pg2_transaksi.sql  —  PG-2: Transaksi ACID janji temu + pembayaran
-- Jalankan BAGIAN PER BAGIAN di psql (jangan sekaligus), ambil screenshot tiap bagian.
-- Dokter 5 praktik hari 1, 3, 5 (Senin, Rabu, Jumat).
-- =====================================================================

-- ---------- (0) Kondisi awal ----------
SELECT count(*) AS jumlah_janji FROM janji_temu;
SELECT count(*) AS jumlah_bayar FROM pembayaran;

-- ---------- (a) Transaksi SUKSES — Rabu 2026-12-09 09:00 ----------
BEGIN;
INSERT INTO janji_temu (id_pasien, id_dokter, id_jadwal, tanggal, jam_slot)
VALUES (1001, 5,
        (SELECT id_jadwal FROM jadwal_praktik WHERE id_dokter = 5 AND hari = 3),
        '2026-12-09', '09:00')
RETURNING id_janji;
INSERT INTO pembayaran (id_janji, jumlah, metode, status_bayar, dibayar_pada)
VALUES (currval('janji_temu_id_janji_seq'), 175000, 'qris', 'lunas', now());
COMMIT;

SELECT * FROM janji_temu WHERE id_dokter = 5 AND tanggal = '2026-12-09';
SELECT * FROM pembayaran;

-- ---------- (b) Transaksi GAGAL -> ROLLBACK — Jumat 2026-12-11 10:00 ----------
-- Sebelum:
SELECT count(*) FROM janji_temu WHERE id_dokter = 5 AND tanggal = '2026-12-11';   -- 0

BEGIN;
INSERT INTO janji_temu (id_pasien, id_dokter, id_jadwal, tanggal, jam_slot)
VALUES (1002, 5,
        (SELECT id_jadwal FROM jadwal_praktik WHERE id_dokter = 5 AND hari = 5),
        '2026-12-11', '10:00');
INSERT INTO pembayaran (id_janji, jumlah, metode)
VALUES (currval('janji_temu_id_janji_seq'), -50000, 'qris');
-- -> ERROR: new row for relation "pembayaran" violates check constraint "pembayaran_jumlah_check"
-- (perintah lain setelah ini ditolak: "current transaction is aborted")
ROLLBACK;

-- Sesudah:
SELECT count(*) FROM janji_temu WHERE id_dokter = 5 AND tanggal = '2026-12-11';   -- tetap 0
SELECT count(*) AS jumlah_janji FROM janji_temu;
SELECT count(*) AS jumlah_bayar FROM pembayaran;
-- Catatan: id_janji berikutnya melompati nilai yang terpakai di transaksi gagal,
-- karena sequence tidak ikut di-rollback. Ini normal, bukan data setengah tersimpan.

-- ---------- (c) Bonus untuk INT-2: slot yang sama ditolak ----------
INSERT INTO janji_temu (id_pasien, id_dokter, id_jadwal, tanggal, jam_slot)
VALUES (1003, 5,
        (SELECT id_jadwal FROM jadwal_praktik WHERE id_dokter = 5 AND hari = 3),
        '2026-12-09', '09:00');
-- -> ERROR: duplicate key value violates unique constraint "uq_slot_aktif"
