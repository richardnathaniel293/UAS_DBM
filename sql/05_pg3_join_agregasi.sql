-- ============================================================================
-- PG-3: JOIN minimal 3 tabel + agregasi GROUP BY
-- ============================================================================

-- JOIN 4 tabel: riwayat janji satu pasien
SELECT jt.id_janji, p.nama_pasien, d.nama_dokter, s.nama_spesialisasi,
       jt.tanggal, jt.jam_slot, jt.status
FROM janji_temu jt
JOIN pasien p       ON p.id_pasien = jt.id_pasien
JOIN dokter d       ON d.id_dokter = jt.id_dokter
JOIN spesialisasi s ON s.id_spesialisasi = d.id_spesialisasi
WHERE jt.id_pasien = 4242
ORDER BY jt.tanggal
LIMIT 20;

-- Agregasi: jumlah janji per dokter (10 teratas)
SELECT d.nama_dokter, count(*) AS jumlah_janji,
       count(*) FILTER (WHERE jt.status = 'batal') AS jumlah_batal
FROM janji_temu jt
JOIN dokter d ON d.id_dokter = jt.id_dokter
GROUP BY d.nama_dokter
ORDER BY jumlah_janji DESC
LIMIT 10;
