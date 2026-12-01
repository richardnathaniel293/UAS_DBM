-- =====================================================================
-- 01_ddl.sql  —  PG-1: Skema PostgreSQL Platform Layanan Klinik Digital
-- Sesuai ERD Milestone 1 (dbdiagram.io)
-- Jalankan sebagai klinik_admin pada database klinik:
--   docker compose exec postgres psql -U klinik_admin -d klinik
--   lalu tempel isi file ini (atau \i /sql/01_ddl.sql jika folder sql di-mount)
-- Bukti: \dt, lalu \d untuk setiap tabel
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS pg_trgm;   -- PG-5
CREATE EXTENSION IF NOT EXISTS vector;    -- PG-6

CREATE TABLE spesialisasi (
  id_spesialisasi   serial PRIMARY KEY,
  nama_spesialisasi varchar(100) NOT NULL UNIQUE
);

CREATE TABLE dokter (
  id_dokter       serial PRIMARY KEY,
  id_spesialisasi int NOT NULL REFERENCES spesialisasi(id_spesialisasi),
  nama_dokter     varchar(150) NOT NULL,
  no_str          varchar(50)  NOT NULL UNIQUE,
  aktif           boolean NOT NULL DEFAULT true
);

CREATE TABLE pasien (
  id_pasien     serial PRIMARY KEY,
  nama_pasien   varchar(150) NOT NULL,
  tanggal_lahir date NOT NULL,
  no_hp         varchar(20) NOT NULL UNIQUE,
  preferensi    jsonb                       -- PG-4
);

CREATE TABLE jadwal_praktik (
  id_jadwal         serial PRIMARY KEY,
  id_dokter         int NOT NULL REFERENCES dokter(id_dokter),
  hari              smallint NOT NULL CHECK (hari BETWEEN 1 AND 7),   -- 1 = Senin
  jam_mulai         time NOT NULL,
  jam_selesai       time NOT NULL,
  durasi_slot_menit smallint NOT NULL CHECK (durasi_slot_menit > 0),
  CHECK (jam_selesai > jam_mulai),
  UNIQUE (id_dokter, hari, jam_mulai),
  UNIQUE (id_jadwal, id_dokter)          -- sasaran FK gabungan dari janji_temu
);

CREATE TABLE janji_temu (
  id_janji    bigserial PRIMARY KEY,
  id_pasien   int NOT NULL REFERENCES pasien(id_pasien),
  id_dokter   int NOT NULL REFERENCES dokter(id_dokter),
  id_jadwal   int NOT NULL,
  tanggal     date NOT NULL,
  jam_slot    time NOT NULL,
  status      varchar(20) NOT NULL DEFAULT 'dipesan'
              CHECK (status IN ('dipesan','selesai','batal')),
  dibuat_pada timestamptz NOT NULL DEFAULT now(),
  -- janji tidak boleh memakai jadwal milik dokter lain
  FOREIGN KEY (id_jadwal, id_dokter) REFERENCES jadwal_praktik(id_jadwal, id_dokter)
);

-- Penjaga terakhir anti double-booking: satu slot dokter hanya untuk satu janji aktif
CREATE UNIQUE INDEX uq_slot_aktif ON janji_temu (id_dokter, tanggal, jam_slot)
  WHERE status <> 'batal';

CREATE TABLE pembayaran (
  id_janji     bigint PRIMARY KEY REFERENCES janji_temu(id_janji) ON DELETE RESTRICT,
  jumlah       numeric(12,2) NOT NULL CHECK (jumlah > 0),
  metode       varchar(30) NOT NULL,
  status_bayar varchar(20) NOT NULL DEFAULT 'menunggu'
               CHECK (status_bayar IN ('menunggu','lunas','gagal')),
  dibayar_pada timestamptz
);

CREATE TABLE artikel_kesehatan (
  id_artikel serial PRIMARY KEY,
  judul      varchar(200) NOT NULL,
  isi        text NOT NULL,
  embedding  vector(3)        -- dimensi: [jantung, gizi, mental]  (PG-6)
);

-- Bukti PG-1 (jalankan di psql):
-- \dt
-- \d spesialisasi
-- \d dokter
-- \d pasien
-- \d jadwal_praktik
-- \d janji_temu
-- \d pembayaran
-- \d artikel_kesehatan
-- \dx
