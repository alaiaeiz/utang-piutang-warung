import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Database SQLite lokal. Semua data disimpan di sini dulu (offline-first),
/// lalu kolom `is_synced` menandai baris yang belum dikirim ke server.
///
/// Hapus dilakukan secara "soft delete" (`is_deleted = 1`) supaya
/// penghapusan saat offline tetap bisa disinkronkan nanti.
class LocalDbService extends GetxService {
  static const dbName = 'utang_warung.db';
  static const _version = 1;

  static const customers = 'customers';
  static const debts = 'debts';
  static const payments = 'payments';

  late final Database db;

  /// [path] boleh diisi saat test (mis. inMemoryDatabasePath).
  Future<LocalDbService> init({String? path}) async {
    final dbPath = path ?? p.join(await getDatabasesPath(), dbName);
    db = await openDatabase(dbPath, version: _version, onCreate: _onCreate);
    return this;
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE $customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT NOT NULL DEFAULT '',
        address TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_synced INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )''');
    batch.execute('''
      CREATE TABLE $debts (
        id TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        amount INTEGER NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        transaction_date TEXT NOT NULL,
        due_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_synced INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )''');
    batch.execute('''
      CREATE TABLE $payments (
        id TEXT PRIMARY KEY,
        debt_id TEXT NOT NULL,
        amount INTEGER NOT NULL,
        payment_date TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        is_synced INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0
      )''');
    batch.execute('CREATE INDEX idx_debts_customer ON $debts(customer_id)');
    batch.execute('CREATE INDEX idx_debts_due ON $debts(due_date)');
    batch.execute('CREATE INDEX idx_payments_debt ON $payments(debt_id)');
    await batch.commit(noResult: true);
  }

  /// Semua baris yang belum dihapus.
  Future<List<Map<String, Object?>>> getAll(String table) =>
      db.query(table, where: 'is_deleted = 0');

  /// Setiap perubahan lokal ditandai belum tersinkron.
  Future<void> insert(String table, Map<String, Object?> row) => db.insert(
        table,
        {...row, 'is_synced': 0, 'is_deleted': 0},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  Future<void> update(String table, Map<String, Object?> row) => db.update(
        table,
        {...row, 'is_synced': 0},
        where: 'id = ?',
        whereArgs: [row['id']],
      );

  Future<void> softDelete(String table, String id) => db.update(
        table,
        {
          'is_deleted': 1,
          'is_synced': 0,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );

  /// Untuk proses sinkronisasi: baris (termasuk yang dihapus) yang
  /// belum terkirim ke server.
  Future<List<Map<String, Object?>>> unsynced(String table) =>
      db.query(table, where: 'is_synced = 0');

  Future<void> markSynced(String table, List<String> ids) async {
    if (ids.isEmpty) return;
    final marks = List.filled(ids.length, '?').join(',');
    await db.update(table, {'is_synced': 1},
        where: 'id IN ($marks)', whereArgs: ids);
  }

  /// Jumlah perubahan lokal yang menunggu sinkronisasi.
  Future<int> pendingSyncCount() async {
    var total = 0;
    for (final t in [customers, debts, payments]) {
      final r = await db.rawQuery(
          'SELECT COUNT(*) AS c FROM $t WHERE is_synced = 0');
      total += (r.first['c'] as int?) ?? 0;
    }
    return total;
  }
}
