import 'package:flutter_test/flutter_test.dart';
import 'package:utang_warung/app/data/models/debt.dart';
import 'package:utang_warung/app/data/models/payment.dart';
import 'package:utang_warung/app/services/debt_calculator.dart';

void main() {
  final calc = DebtCalculator();
  final t = DateTime(2026, 12, 1);

  Debt makeDebt(String id, int amount, {DateTime? due}) => Debt(
        id: id,
        customerId: 'c1',
        amount: amount,
        transactionDate: t,
        dueDate: due ?? DateTime(2026, 12, 10),
        createdAt: t,
        updatedAt: t,
      );

  Payment pay(String debtId, int amount, {String? id}) => Payment(
        id: id ?? '$debtId-$amount',
        debtId: debtId,
        amount: amount,
        paymentDate: t,
        createdAt: t,
        updatedAt: t,
      );

  final debt = makeDebt('d1', 50000);

  group('sisa utang', () {
    test('tanpa cicilan, sisa sama dengan nominal', () {
      expect(calc.remaining(debt, []), 50000);
    });

    test('satu cicilan mengurangi sisa', () {
      expect(calc.remaining(debt, [pay('d1', 20000)]), 30000);
    });

    test('beberapa cicilan dijumlahkan', () {
      final payments = [pay('d1', 10000), pay('d1', 15000), pay('d1', 5000)];
      expect(calc.totalPaid(debt, payments), 30000);
      expect(calc.remaining(debt, payments), 20000);
    });

    test('cicilan utang lain tidak ikut dihitung', () {
      expect(calc.remaining(debt, [pay('d2', 40000)]), 50000);
    });

    test('sisa tidak pernah negatif', () {
      expect(calc.remaining(debt, [pay('d1', 60000)]), 0);
    });
  });

  group('total piutang', () {
    test('jumlah sisa dari beberapa utang', () {
      final d2 = makeDebt('d2', 30000);
      final payments = [pay('d1', 20000), pay('d2', 30000)];
      // d1 sisa 30000, d2 lunas
      expect(calc.totalReceivable([debt, d2], payments), 30000);
    });

    test('tanpa utang, total piutang 0', () {
      expect(calc.totalReceivable([], []), 0);
    });
  });

  group('status', () {
    test('lunas jika cicilan pas sama dengan nominal', () {
      expect(calc.status(debt, [pay('d1', 20000), pay('d1', 30000)]),
          DebtStatus.lunas);
    });

    test('lunas tetap lunas walau sudah lewat jatuh tempo', () {
      expect(
          calc.status(debt, [pay('d1', 50000)], now: DateTime(2027, 1, 1)),
          DebtStatus.lunas);
    });

    test('belum lunas pada hari jatuh tempo', () {
      expect(calc.status(debt, [], now: DateTime(2026, 12, 10, 23, 59)),
          DebtStatus.belumLunas);
    });

    test('jatuh tempo sehari setelah tanggal jatuh tempo', () {
      expect(calc.status(debt, [], now: DateTime(2026, 12, 11)),
          DebtStatus.jatuhTempo);
    });

    test('cicilan sebagian setelah jatuh tempo tetap jatuh tempo', () {
      expect(
          calc.status(debt, [pay('d1', 10000)], now: DateTime(2026, 12, 20)),
          DebtStatus.jatuhTempo);
    });
  });

  group('validasi cicilan', () {
    test('nol, kosong, atau negatif ditolak', () {
      expect(calc.validatePayment(0, debt, []), isNotNull);
      expect(calc.validatePayment(null, debt, []), isNotNull);
      expect(calc.validatePayment(-5, debt, []), isNotNull);
    });

    test('melebihi sisa ditolak, pas sisa diterima', () {
      final payments = [pay('d1', 20000)];
      expect(calc.validatePayment(30001, debt, payments), isNotNull);
      expect(calc.validatePayment(30000, debt, payments), isNull);
    });

    test('edit cicilan: cicilan lama tidak dihitung dua kali', () {
      final lama = pay('d1', 20000, id: 'p-lama');
      // Tanpa cicilan lama, sisa kembali 50000, jadi 45000 valid.
      expect(calc.validatePayment(45000, debt, []), isNull);
      // Dengan cicilan lama ikut dihitung, 45000 melebihi sisa 30000.
      expect(calc.validatePayment(45000, debt, [lama]), isNotNull);
    });
  });
}
