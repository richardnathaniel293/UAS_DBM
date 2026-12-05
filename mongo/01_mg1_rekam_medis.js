// ============================================================================
// MG-1: Polymorphic pattern pada koleksi rekam_medis & query nested field
// ============================================================================

use klinik

db.rekam_medis.insertMany([
  { id_pasien: 1001, id_dokter: 12, jenis: "lab_darah",
    tanggal: ISODate("2026-10-20T09:00:00Z"),
    hasil: { hemoglobin: { nilai: 13.5, satuan: "g/dL" },
             leukosit:   { nilai: 7200, satuan: "/uL" } } },
  { id_pasien: 1003, id_dokter: 12, jenis: "lab_darah",
    tanggal: ISODate("2026-10-22T08:30:00Z"),
    hasil: { hemoglobin: { nilai: 11.2, satuan: "g/dL" },
             trombosit:  { nilai: 250000, satuan: "/uL" } } },
  { id_pasien: 1002, id_dokter: 15, jenis: "radiologi",
    tanggal: ISODate("2026-10-21T10:30:00Z"),
    hasil: { modalitas: "rontgen_thorax", temuan: ["infiltrat minimal"],
             kesimpulan: "dalam batas normal",
             lampiran: { nama_berkas: "thorax_1002.jpg", ukuran_kb: 340 } } }
]);

// Filter pada field bersarang (nested)
db.rekam_medis.find({ "hasil.hemoglobin.nilai": { $lt: 12 } });
db.rekam_medis.find({ jenis: "radiologi", "hasil.modalitas": "rontgen_thorax" });
