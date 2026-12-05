-- ============================================================================
-- PG-5: pg_trgm, pencarian nama dokter yang toleran salah ketik
-- ============================================================================

CREATE INDEX idx_dokter_nama_trgm ON dokter USING GIN (nama_dokter gin_trgm_ops);

-- Salah ketik "Hendara Gunawn" tetap menemukan "Hendra Gunawan"
SELECT nama_dokter, similarity(nama_dokter, 'Hendara Gunawn') AS skor
FROM dokter
WHERE nama_dokter % 'Hendara Gunawn'
ORDER BY skor DESC
LIMIT 5;

-- Pencarian sebagian kata
SELECT nama_dokter FROM dokter WHERE nama_dokter ILIKE '%gunaw%';
\di
