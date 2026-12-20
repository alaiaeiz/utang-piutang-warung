import '../../data/models/customer.dart';
import '../../data/models/debt.dart';
import '../../data/models/payment.dart';
import '../../services/debt_calculator.dart';

/// Satu utang yang belum lunas dan sudah/hampir jatuh tempo.
class DueItem {
  final Debt debt;
  final Customer? customer;
  final int remaining;

  /// Selisih hari ke jatuh tempo: 0 = hari ini, negatif = sudah lewat.
  final int daysLeft;

  const DueItem({
    required this.debt,
    required this.customer,
    required this.remaining,
    required this.daysLeft,
  });

  bool get isOverdue => daysLeft < 0;

  String get customerName => customer?.name ?? '(pelanggan dihapus)';

  String get dueLabel {
    if (daysLeft < 0) return 'Lewat ${-daysLeft} hari';
    if (daysLeft == 0) return 'Jatuh tempo hari ini';
    if (daysLeft == 1) return 'Jatuh tempo besok';
    return '$daysLeft hari lagi';
  }
}

/// Ringkasan dashboard. Dihitung dari data lokal tanpa bergantung widget.
class DashboardSummary {
  final int totalReceivable;
  final int customerCount;
  final int activeDebtCount;
  final int overdueCount;

  /// Utang belum lunas yang lewat atau mendekati jatuh tempo,
  /// urut dari yang paling mendesak.
  final List<DueItem> dueSoon;

  const DashboardSummary({
    required this.totalReceivable,
    required this.customerCount,
    required this.activeDebtCount,
    required this.overdueCount,
    required this.dueSoon,
  });

  static const empty = DashboardSummary(
    totalReceivable: 0,
    customerCount: 0,
    activeDebtCount: 0,
    overdueCount: 0,
    dueSoon: [],
  );

  /// [withinDays]: batas "mendekati jatuh tempo" (termasuk hari ini).
  factory DashboardSummary.compute({
    required List<Customer> customers,
    required List<Debt> debts,
    required List<Payment> payments,
    required DebtCalculator calc,
    DateTime? now,
    int withinDays = 3,
  }) {
    final today = now ?? DateTime.now();
    final byId = {for (final c in customers) c.id: c};

    var active = 0;
    var overdue = 0;
    final due = <DueItem>[];

    for (final d in debts) {
      final sisa = calc.remaining(d, payments);
      if (sisa == 0) continue;
      active++;
      final days = daysBetween(today, d.dueDate);
      if (days < 0) overdue++;
      if (days <= withinDays) {
        due.add(DueItem(
          debt: d,
          customer: byId[d.customerId],
          remaining: sisa,
          daysLeft: days,
        ));
      }
    }
    due.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    return DashboardSummary(
      totalReceivable: calc.totalReceivable(debts, payments),
      customerCount: customers.length,
      activeDebtCount: active,
      overdueCount: overdue,
      dueSoon: due,
    );
  }

  /// Selisih hari kalender (jam diabaikan).
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }
}
