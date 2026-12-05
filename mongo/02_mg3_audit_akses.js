// ============================================================================
// MG-3: Seeding 200.000 dokumen audit_akses + explain sebelum & sesudah indeks
// ============================================================================

use klinik

const rekam = db.rekam_medis.find({}, { _id: 1 }).toArray().map(d => d._id);
let batch = [];
for (let i = 1; i <= 200000; i++) {
  batch.push({
    user: "u" + String(i % 5000).padStart(4, "0"),
    id_rekam: rekam[i % rekam.length],
    aksi: ["baca", "ubah", "cetak"][i % 3],
    waktu: new Date(Date.UTC(2026, 0, 1) + i * 60000),
    ip: "10.0.0." + (i % 250 + 1)
  });
  if (batch.length === 10000) { db.audit_akses.insertMany(batch); batch = []; }
}
db.audit_akses.countDocuments();      // 200000

// 1) SEBELUM indeks (COLLSCAN + SORT)
db.audit_akses.find({ user: "u0042",
    waktu: { $gte: ISODate("2026-01-01"), $lt: ISODate("2026-02-01") } })
  .sort({ waktu: -1 })
  .explain("executionStats");

// 2) Buat compound index sesuai aturan ESR (Equality user, Sort/Range waktu)
db.audit_akses.createIndex({ user: 1, waktu: -1 });
db.audit_akses.getIndexes();

// 3) SESUDAH indeks (IXSCAN + FETCH)
db.audit_akses.find({ user: "u0042",
    waktu: { $gte: ISODate("2026-01-01"), $lt: ISODate("2026-02-01") } })
  .sort({ waktu: -1 })
  .explain("executionStats");
