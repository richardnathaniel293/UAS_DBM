// ============================================================================
// SEC-2: Pembuatan user MongoDB dengan role terbatas (readWrite pada db klinik)
// Catatan: password diisi interaktif via passwordPrompt() (tanpa hardcoded)
// ============================================================================

use klinik

db.createUser({
  user: "app_klinik",
  pwd: passwordPrompt(),
  roles: [ { role: "readWrite", db: "klinik" } ]
});
db.getUsers();

// Pengujian di dalam sesi login app_klinik:
// db.rekam_medis.countDocuments();                  // berhasil
// db.getSiblingDB("admin").system.users.find();     // ditolak: not authorized
