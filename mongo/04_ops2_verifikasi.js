// ============================================================================
// OPS-2: Backup (mongodump), Restore (mongorestore), dan Verifikasi MongoDB
// ============================================================================

// Perintah PowerShell yang dijalankan di host:
// 1. Backup:
//    docker compose exec mongo sh -c 'mongodump -u "$MONGO_INITDB_ROOT_USERNAME" -p "$MONGO_INITDB_ROOT_PASSWORD" --authenticationDatabase admin --db klinik --archive=/tmp/klinik_mongo.archive'
// 2. Restore ke database baru (klinik_restore):
//    docker compose exec mongo sh -c 'mongorestore -u "$MONGO_INITDB_ROOT_USERNAME" -p "$MONGO_INITDB_ROOT_PASSWORD" --authenticationDatabase admin --archive=/tmp/klinik_mongo.archive --nsFrom "klinik.*" --nsTo "klinik_restore.*"'

// Verifikasi perbandingan jumlah dokumen di mongosh (login admin):
["rekam_medis", "audit_akses"].forEach(c => print(c,
  db.getSiblingDB("klinik")[c].countDocuments(),
  db.getSiblingDB("klinik_restore")[c].countDocuments()));
