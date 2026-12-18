import '../models/debt.dart';

abstract class DebtRepository {
  Future<List<Debt>> getAll();
  Future<void> add(Debt debt);
  Future<void> update(Debt debt);
  Future<void> delete(String id);
}

/// Sementara di memori. Ganti dengan SQLite/Firestore nanti.
class InMemoryDebtRepository implements DebtRepository {
  final List<Debt> _data = [];

  @override
  Future<List<Debt>> getAll() async => List.of(_data);

  @override
  Future<void> add(Debt debt) async => _data.add(debt);

  @override
  Future<void> update(Debt debt) async {
    final i = _data.indexWhere((d) => d.id == debt.id);
    if (i != -1) _data[i] = debt;
  }

  @override
  Future<void> delete(String id) async =>
      _data.removeWhere((d) => d.id == id);
}
