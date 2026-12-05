-- ============================================================================
-- PG-6: pgvector, pencarian semantik artikel
-- Dimensi vector(3): [jantung, gizi, mental] (bobot topik 0-1 buatan manual)
-- ============================================================================

INSERT INTO artikel_kesehatan (judul, isi, embedding) VALUES
 ('Mengenal gejala serangan jantung',         'Nyeri dada, sesak napas, keringat dingin.', '[0.9,0.1,0.1]'),
 ('Menu sarapan bergizi untuk anak sekolah',  'Karbohidrat, protein, dan buah.',           '[0.1,0.9,0.1]'),
 ('Pola makan rendah garam untuk hipertensi', 'Batasi garam agar tekanan darah stabil.',   '[0.7,0.7,0.0]'),
 ('Mengelola stres menjelang ujian',          'Atur waktu belajar dan istirahat.',         '[0.1,0.1,0.9]'),
 ('Olahraga ringan untuk menjaga jantung',    'Jalan kaki 30 menit setiap hari.',          '[0.8,0.2,0.3]'),
 ('Tidur cukup agar pikiran tetap segar',     'Tidur 7-8 jam per malam.',                  '[0.2,0.1,0.8]');

-- Kueri "menjaga jantung lewat makanan" = [0.8, 0.5, 0.0]
SELECT id_artikel, judul, embedding <=> '[0.8,0.5,0.0]' AS jarak_cosine
FROM artikel_kesehatan
ORDER BY embedding <=> '[0.8,0.5,0.0]'
LIMIT 3;
