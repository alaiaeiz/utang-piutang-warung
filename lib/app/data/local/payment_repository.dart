import '../models/payment.dart';

abstract class PaymentRepository {
  Future<List<Payment>> getAll();
  Future<void> add(Payment payment);
  Future<void> update(Payment payment);
  Future<void> delete(String id);
}

/// Sementara di memori. Ganti dengan SQLite/Firestore nanti.
class InMemoryPaymentRepository implements PaymentRepository {
  final List<Payment> _data = [];

  @override
  Future<List<Payment>> getAll() async => List.of(_data);

  @override
  Future<void> add(Payment payment) async => _data.add(payment);

  @override
  Future<void> update(Payment payment) async {
    final i = _data.indexWhere((p) => p.id == payment.id);
    if (i != -1) _data[i] = payment;
  }

  @override
  Future<void> delete(String id) async =>
      _data.removeWhere((p) => p.id == id);
}
