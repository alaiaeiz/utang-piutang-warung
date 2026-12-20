
import 'package:flutter/foundation.dart';

import '../../services/local_db_service.dart';
import '../../services/firestore_sync_service.dart';

import '../models/customer.dart';
import '../models/debt.dart';
import '../models/payment.dart';

import 'customer_data.dart';
import 'debt_repository.dart';
import 'payment_repository.dart';

// ======================================================
// CUSTOMER REPOSITORY
// ======================================================

class SqliteCustomerRepository implements CustomerRepository {
  SqliteCustomerRepository(this._db, this._sync);

  final LocalDbService _db;
  final FirestoreSyncService _sync;

  static const _table = LocalDbService.customers;

  @override
  Future<List<Customer>> getAll() async {
    final data = await _db.getAll(_table);
    return data.map(Customer.fromMap).toList();
  }

  @override
  Future<void> add(Customer customer) async {
    await _db.insert(_table, customer.toMap());
    await _syncData();
  }

  @override
  Future<void> update(Customer customer) async {
    await _db.update(_table, customer.toMap());
    await _syncData();
  }

  @override
  Future<void> delete(String id) async {
    await _db.softDelete(_table, id);
    await _syncData();
  }

  Future<void> _syncData() async {
    try {
      await _sync.sync();
    } catch (e) {
      debugPrint('Customer sync error: $e');
    }
  }
}

// ======================================================
// DEBT REPOSITORY
// ======================================================

class SqliteDebtRepository implements DebtRepository {
  SqliteDebtRepository(this._db, this._sync);

  final LocalDbService _db;
  final FirestoreSyncService _sync;

  static const _table = LocalDbService.debts;

  @override
  Future<List<Debt>> getAll() async {
    final data = await _db.getAll(_table);
    return data.map(Debt.fromMap).toList();
  }

  @override
  Future<void> add(Debt debt) async {
    await _db.insert(_table, debt.toMap());
    await _syncData();
  }

  @override
  Future<void> update(Debt debt) async {
    await _db.update(_table, debt.toMap());
    await _syncData();
  }

  @override
  Future<void> delete(String id) async {
    await _db.softDelete(_table, id);
    await _syncData();
  }

  Future<void> _syncData() async {
    try {
      await _sync.sync();
    } catch (e) {
      debugPrint('Debt sync error: $e');
    }
  }
}

// ======================================================
// PAYMENT REPOSITORY
// ======================================================

class SqlitePaymentRepository implements PaymentRepository {
  SqlitePaymentRepository(this._db, this._sync);

  final LocalDbService _db;
  final FirestoreSyncService _sync;

  static const _table = LocalDbService.payments;

  @override
  Future<List<Payment>> getAll() async {
    final data = await _db.getAll(_table);
    return data.map(Payment.fromMap).toList();
  }

  @override
  Future<void> add(Payment payment) async {
    await _db.insert(_table, payment.toMap());
    await _syncData();
  }

  @override
  Future<void> update(Payment payment) async {
    await _db.update(_table, payment.toMap());
    await _syncData();
  }

  @override
  Future<void> delete(String id) async {
    await _db.softDelete(_table, id);
    await _syncData();
  }

  Future<void> _syncData() async {
    try {
      await _sync.sync();
    } catch (e) {
      debugPrint('Payment sync error: $e');
    }
  }
}
