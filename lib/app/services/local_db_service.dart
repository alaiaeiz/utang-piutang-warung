
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDbService extends GetxService {
  static const dbName = 'utang_warung.db';
  static const _version = 1;

  static const customers = 'customers';
  static const debts = 'debts';
  static const payments = 'payments';

  Database? _database;

Database get db {
  final database = _database;

  if (database == null) {
    throw StateError('Database belum diinisialisasi.');
  }

  return database;
}

Future<void> switchUser(String? uid, {String? path}) async {
  // Tutup koneksi database sebelumnya, tetapi jangan hapus filenya.
  if (_database != null) {
    await _database!.close();
    _database = null;
  }

  // null berarti tidak ada pengguna yang sedang login.
  if (uid == null) return;

  final safeUid = uid.replaceAll(
    RegExp(r'[^a-zA-Z0-9_-]'),
    '_',
  );

  final dbPath = path ??
      p.join(
        await getDatabasesPath(),
        'utang_warung_$safeUid.db',
      );

  _database = await openDatabase(
    dbPath,
    version: _version,
    onCreate: _onCreate,
  );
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
      )
    ''');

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
      )
    ''');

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
      )
    ''');

    batch.execute(
      'CREATE INDEX idx_debts_customer ON $debts(customer_id)',
    );

    batch.execute(
      'CREATE INDEX idx_debts_due ON $debts(due_date)',
    );

    batch.execute(
      'CREATE INDEX idx_payments_debt ON $payments(debt_id)',
    );

    await batch.commit(noResult: true);
  }

  Future<List<Map<String, Object?>>> getAll(String table) {
    _validateTable(table);

    return db.query(
      table,
      where: 'is_deleted = 0',
    );
  }

  Future<void> insert(
    String table,
    Map<String, Object?> row,
  ) async {
    _validateTable(table);

    await db.insert(
      table,
      {
        ...row,
        'is_synced': 0,
        'is_deleted': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(
    String table,
    Map<String, Object?> row,
  ) async {
    _validateTable(table);

    await db.update(
      table,
      {
        ...row,
        'is_synced': 0,
      },
      where: 'id = ?',
      whereArgs: [row['id']],
    );
  }

  Future<void> softDelete(
    String table,
    String id,
  ) async {
    _validateTable(table);

    await db.update(
      table,
      {
        'is_deleted': 1,
        'is_synced': 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, Object?>>> unsynced(String table) {
    _validateTable(table);

    return db.query(
      table,
      where: 'is_synced = 0',
    );
  }

  Future<void> markSynced(
    String table,
    List<String> ids,
  ) async {
    _validateTable(table);

    if (ids.isEmpty) return;

    final marks = List.filled(ids.length, '?').join(',');

    await db.update(
      table,
      {'is_synced': 1},
      where: 'id IN ($marks)',
      whereArgs: ids,
    );
  }

  /// Memasukkan atau memperbarui data dari Firestore.
  ///
  /// Perubahan lokal yang belum tersinkron tidak ditimpa.
 

Future<void> upsertFromRemote(
  String table,
  Map<String, Object?> row,
) async {
  _validateTable(table);

  final id = row['id'];

  if (id == null) {
    throw ArgumentError('ID data tidak boleh kosong.');
  }

  final existing = await db.query(
    table,
    where: 'id = ?',
    whereArgs: [id],
    limit: 1,
  );

  // Jangan menimpa data lokal yang belum tersinkron.
  if (existing.isNotEmpty &&
      existing.first['is_synced'] == 0) {
    return;
  }

  await db.insert(
    table,
    row,
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}


  Future<int> pendingSyncCount() async {
    var total = 0;

    for (final table in [customers, debts, payments]) {
      final result = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM $table WHERE is_synced = 0',
      );

      total += (result.first['c'] as int?) ?? 0;
    }

    return total;
  }

  void _validateTable(String table) {
    const allowedTables = [
      customers,
      debts,
      payments,
    ];

    if (!allowedTables.contains(table)) {
      throw ArgumentError('Nama tabel tidak valid: $table');
    }
  }
}
