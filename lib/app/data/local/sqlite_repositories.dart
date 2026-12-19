import '../../services/local_db_service.dart';
import '../models/customer.dart';
import '../models/debt.dart';
import '../models/payment.dart';
import 'customer_data.dart';
import 'debt_repository.dart';
import 'payment_repository.dart';

/// Implementasi SQLite dari kontrak repository milik modul pelanggan/utang.
/// Controller tidak perlu diubah: cukup daftarkan kelas ini di main.dart.

class SqliteCustomerRepository implements CustomerRepository {
  SqliteCustomerRepository(this._db);
  final LocalDbService _db;
  static const _t = LocalDbService.customers;

  @override
  Future<List<Customer>> getAll() async =>
      (await _db.getAll(_t)).map(Customer.fromMap).toList();

  @override
  Future<void> add(Customer customer) => _db.insert(_t, customer.toMap());

  @override
  Future<void> update(Customer customer) => _db.update(_t, customer.toMap());

  @override
  Future<void> delete(String id) => _db.softDelete(_t, id);
}

class SqliteDebtRepository implements DebtRepository {
  SqliteDebtRepository(this._db);
  final LocalDbService _db;
  static const _t = LocalDbService.debts;

  @override
  Future<List<Debt>> getAll() async =>
      (await _db.getAll(_t)).map(Debt.fromMap).toList();

  @override
  Future<void> add(Debt debt) => _db.insert(_t, debt.toMap());

  @override
  Future<void> update(Debt debt) => _db.update(_t, debt.toMap());

  @override
  Future<void> delete(String id) => _db.softDelete(_t, id);
}

class SqlitePaymentRepository implements PaymentRepository {
  SqlitePaymentRepository(this._db);
  final LocalDbService _db;
  static const _t = LocalDbService.payments;

  @override
  Future<List<Payment>> getAll() async =>
      (await _db.getAll(_t)).map(Payment.fromMap).toList();

  @override
  Future<void> add(Payment payment) => _db.insert(_t, payment.toMap());

  @override
  Future<void> update(Payment payment) => _db.update(_t, payment.toMap());

  @override
  Future<void> delete(String id) => _db.softDelete(_t, id);
}
