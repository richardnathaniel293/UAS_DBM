-- =====================================================================
-- 02_seed.sql  —  Data dummy dasar (fiktif, bukan data nyata)
-- Jalankan setelah 01_ddl.sql
-- Hasil yang diharapkan: spesialisasi 10, dokter 100, pasien 10000, jadwal_praktik 300
-- =====================================================================

INSERT INTO spesialisasi (nama_spesialisasi) VALUES
 ('Umum'),('Anak'),('Penyakit Dalam'),('Jantung'),('Kulit'),
 ('Mata'),('THT'),('Saraf'),('Gigi'),('Kandungan');

-- 100 dokter, nama unik dari kombinasi nama depan x nama belakang
-- (contoh: id 57 = 'Hendra Gunawan', dipakai untuk uji pg_trgm PG-5)
INSERT INTO dokter (id_spesialisasi, nama_dokter, no_str)
SELECT 1 + i % 10,
  (ARRAY['Andi','Budi','Citra','Dewi','Eko','Fajar','Gita','Hendra','Indah','Joko'])[1 + i % 10] || ' ' ||
  (ARRAY['Santoso','Wijaya','Halim','Pratama','Kusuma','Gunawan','Setiawan','Hartono','Susanto','Tanoto'])[1 + (i/10) % 10],
  'STR-' || lpad(i::text, 5, '0')
FROM generate_series(1,100) i;

-- 10.000 pasien dummy; preferensi JSONB sengaja bervariasi (PG-4)
INSERT INTO pasien (nama_pasien, tanggal_lahir, no_hp, preferensi)
SELECT 'Pasien ' || lpad(i::text, 5, '0'),
       date '1960-01-01' + (random()*20000)::int,
       '08' || lpad(i::text, 10, '0'),
       CASE i % 4
         WHEN 0 THEN '{"bahasa":"id","notifikasi":["email"]}'
         WHEN 1 THEN '{"bahasa":"en","notifikasi":["sms","email"],"alergi":["penisilin"]}'
         WHEN 2 THEN '{"bahasa":"id","dokter_favorit":12}'
       END::jsonb
FROM generate_series(1,10000) i;

-- Tiap dokter praktik 3 hari/minggu, 08:00–16:00, slot 30 menit (16 slot per hari)
-- dokter ganjil: hari 1,3,5 (Sen, Rab, Jum); dokter genap: hari 2,4,6 (Sel, Kam, Sab)
INSERT INTO jadwal_praktik (id_dokter, hari, jam_mulai, jam_selesai, durasi_slot_menit)
SELECT d, h, '08:00', '16:00', 30
FROM generate_series(1,100) d, generate_series(1,6) h
WHERE (d + h) % 2 = 0;

-- Cek hasil seed:
SELECT 'spesialisasi' AS tabel, count(*) FROM spesialisasi
UNION ALL SELECT 'dokter', count(*) FROM dokter
UNION ALL SELECT 'pasien', count(*) FROM pasien
UNION ALL SELECT 'jadwal_praktik', count(*) FROM jadwal_praktik;

SELECT id_dokter, array_agg(hari ORDER BY hari) AS hari_praktik
FROM jadwal_praktik WHERE id_dokter IN (5, 6) GROUP BY id_dokter;   -- 5 -> {1,3,5}, 6 -> {2,4,6}
