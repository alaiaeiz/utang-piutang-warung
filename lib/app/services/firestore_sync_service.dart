
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'local_db_service.dart';

class FirestoreSyncService {
  FirestoreSyncService(this._db);

  final LocalDbService _db;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isSyncing = false;

  String get _uid {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('Pengguna belum login.');
    }

    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> _collection(
    String name,
  ) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection(name);
  }

  Future<void> sync() async {
    if (_isSyncing || _auth.currentUser == null) {
      return;
    }

    _isSyncing = true;

    try {
      await _syncTable(
        LocalDbService.customers,
        'customers',
      );

      await _syncTable(
        LocalDbService.debts,
        'debts',
      );

      await _syncTable(
        LocalDbService.payments,
        'payments',
      );

      debugPrint('Firestore sync berhasil.');
    } catch (e) {
      debugPrint('Firestore sync gagal: $e');
      rethrow;
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncTable(
    String localTable,
    String remoteCollection,
  ) async {
    final collection = _collection(remoteCollection);

    // ==============================================
    // 1. SQLITE -> FIRESTORE
    // ==============================================

    final pending = await _db.unsynced(localTable);

    for (final row in pending) {
      final id = row['id'] as String;

      final data = Map<String, dynamic>.from(row);

      data.remove('is_synced');

      data['is_deleted'] = row['is_deleted'] == 1;

      await collection.doc(id).set(data);

      await _db.markSynced(
        localTable,
        [id],
      );
    }

    // ==============================================
    // 2. FIRESTORE -> SQLITE
    // ==============================================

    final snapshot = await collection.get();

    for (final document in snapshot.docs) {
      final data = document.data();

      final row = <String, Object?>{
        ...data,
        'id': document.id,
        'is_synced': 1,
        'is_deleted': data['is_deleted'] == true ? 1 : 0,
      };

      await _db.upsertFromRemote(
        localTable,
        row,
      );
    }
  }
}
