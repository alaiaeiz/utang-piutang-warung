import '../data/models/debt.dart';
import '../data/models/payment.dart';

enum DebtStatus { lunas, belumLunas, jatuhTempo }

/// Logika perhitungan utang. Tidak bergantung pada widget atau database.
class DebtCalculator {
  int totalPaid(Debt debt, List<Payment> payments) => payments
      .where((p) => p.debtId == debt.id)
      .fold(0, (sum, p) => sum + p.amount);

  int remaining(Debt debt, List<Payment> payments) {
    final sisa = debt.amount - totalPaid(debt, payments);
    return sisa < 0 ? 0 : sisa;
  }

  /// Total piutang: jumlah sisa semua utang (dipakai dashboard).
  int totalReceivable(List<Debt> debts, List<Payment> payments) =>
      debts.fold(0, (sum, d) => sum + remaining(d, payments));

  /// Jatuh Tempo berlaku mulai sehari SETELAH tanggal jatuh tempo.
  DebtStatus status(Debt debt, List<Payment> payments, {DateTime? now}) {
    if (remaining(debt, payments) == 0) return DebtStatus.lunas;
    final today = _dateOnly(now ?? DateTime.now());
    return today.isAfter(_dateOnly(debt.dueDate))
        ? DebtStatus.jatuhTempo
        : DebtStatus.belumLunas;
  }

  /// null berarti valid.
  String? validatePayment(int? amount, Debt debt, List<Payment> payments) {
    if (amount == null || amount <= 0) return 'Nominal harus lebih dari 0.';
    if (amount > remaining(debt, payments)) return 'Melebihi sisa utang.';
    return null;
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
