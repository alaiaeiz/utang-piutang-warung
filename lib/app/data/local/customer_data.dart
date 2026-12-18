import '../models/customer.dart';

/// Kontrak penyimpanan pelanggan. Controller hanya tahu kelas ini,
/// jadi nanti implementasinya bisa diganti SQLite/Firestore tanpa ubah UI.
abstract class CustomerRepository {
  Future<List<Customer>> getAll();
  Future<void> add(Customer customer);
  Future<void> update(Customer customer);
  Future<void> delete(String id);
}

/// Sementara: data hanya di memori (hilang saat aplikasi ditutup).
class InMemoryCustomerRepository implements CustomerRepository {
  final List<Customer> _data = [];

  @override
  Future<List<Customer>> getAll() async => List.of(_data);

  @override
  Future<void> add(Customer customer) async => _data.add(customer);

  @override
  Future<void> update(Customer customer) async {
    final i = _data.indexWhere((c) => c.id == customer.id);
    if (i != -1) _data[i] = customer;
  }

  @override
  Future<void> delete(String id) async =>
      _data.removeWhere((c) => c.id == id);
}
