-- ============================================================================
-- PG-4: JSONB (->>, @>) + indeks GIN
-- ============================================================================

-- ->> mengambil nilai sebagai teks
SELECT id_pasien, nama_pasien, preferensi ->> 'bahasa' AS bahasa
FROM pasien
WHERE preferensi ->> 'bahasa' = 'en'
LIMIT 5;

-- @> "mengandung"
SELECT count(*) AS pasien_alergi_penisilin
FROM pasien
WHERE preferensi @> '{"alergi":["penisilin"]}';

-- Indeks GIN
CREATE INDEX idx_pasien_preferensi_gin ON pasien USING GIN (preferensi);
\di

-- Opsional (seperti demo Week 10): lihat GIN dipakai
SET enable_seqscan = off;   -- hanya untuk demo
EXPLAIN SELECT nama_pasien FROM pasien WHERE preferensi @> '{"alergi":["penisilin"]}';
RESET enable_seqscan;
