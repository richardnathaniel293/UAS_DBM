-- ============================================================================
-- SEC-1: Role PostgreSQL dengan hak minimum (app_ro dan app_rw)
-- Catatan: password diisi interaktif via \password di psql (tanpa hardcoded password)
-- ============================================================================

CREATE ROLE app_ro LOGIN;
CREATE ROLE app_rw LOGIN;
\password app_ro
\password app_rw

GRANT CONNECT ON DATABASE klinik TO app_ro, app_rw;
GRANT USAGE ON SCHEMA public TO app_ro, app_rw;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_ro;
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO app_rw;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO app_rw;

\du

-- Uji hak akses app_ro (hanya boleh membaca)
SET ROLE app_ro;
SELECT count(*) FROM dokter;                                     -- berhasil
INSERT INTO spesialisasi (nama_spesialisasi) VALUES ('Uji');     -- ERROR: permission denied
RESET ROLE;

-- Uji hak akses app_rw (tidak diberi hak DELETE)
SET ROLE app_rw;
DELETE FROM pembayaran WHERE id_janji = 1;                       -- ERROR: permission denied
RESET ROLE;
