import '../../data/models/customer.dart';
import '../../data/models/debt.dart';
import '../../data/models/payment.dart';

enum HistoryType { utang, cicilan }

/// Satu baris riwayat: utang baru atau cicilan.
class HistoryEntry {
  final HistoryType type;
  final DateTime date;
  final DateTime createdAt;
  final int amount;
  final Customer? customer;
  final String description;

  const HistoryEntry({
    required this.type,
    required this.date,
    required this.createdAt,
    required this.amount,
    required this.customer,
    required this.description,
  });

  String get customerName => customer?.name ?? '(pelanggan dihapus)';

  /// Gabungkan utang dan cicilan, terbaru di atas.
  static List<HistoryEntry> build({
    required List<Customer> customers,
    required List<Debt> debts,
    required List<Payment> payments,
  }) {
    final customerById = {for (final c in customers) c.id: c};
    final debtById = {for (final d in debts) d.id: d};

    final list = <HistoryEntry>[
      for (final d in debts)
        HistoryEntry(
          type: HistoryType.utang,
          date: d.transactionDate,
          createdAt: d.createdAt,
          amount: d.amount,
          customer: customerById[d.customerId],
          description: d.description.isEmpty ? 'Utang baru' : d.description,
        ),
      for (final p in payments)
        HistoryEntry(
          type: HistoryType.cicilan,
          date: p.paymentDate,
          createdAt: p.createdAt,
          amount: p.amount,
          customer: customerById[debtById[p.debtId]?.customerId],
          description: p.note.isNotEmpty
              ? p.note
              : 'Cicilan ${debtById[p.debtId]?.description ?? ''}'.trim(),
        ),
    ];

    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }
}
