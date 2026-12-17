import 'package:flutter_test/flutter_test.dart';
import 'package:utang_warung/app/data/models/debt.dart';
import 'package:utang_warung/app/data/models/payment.dart';
import 'package:utang_warung/app/services/debt_calculator.dart';

void main() {
  final calc = DebtCalculator();
  final t = DateTime(2026, 12, 1);
  final debt = Debt(
    id: 'd1',
    customerId: 'c1',
    amount: 50000,
    transactionDate: t,
    dueDate: DateTime(2026, 12, 10),
    createdAt: t,
    updatedAt: t,
  );
  Payment pay(int amount) => Payment(
      id: 'p$amount',
      debtId: 'd1',
      amount: amount,
      paymentDate: t,
      createdAt: t,
      updatedAt: t);

  test('sisa dan total piutang', () {
    expect(calc.remaining(debt, [pay(20000)]), 30000);
    expect(calc.totalReceivable([debt], [pay(20000)]), 30000);
  });

  test('status', () {
    expect(calc.status(debt, [pay(50000)]), DebtStatus.lunas);
    expect(calc.status(debt, [], now: DateTime(2026, 12, 10, 23)),
        DebtStatus.belumLunas);
    expect(calc.status(debt, [], now: DateTime(2026, 12, 11)),
        DebtStatus.jatuhTempo);
  });

  test('validasi cicilan', () {
    expect(calc.validatePayment(0, debt, []), isNotNull);
    expect(calc.validatePayment(60000, debt, []), isNotNull);
    expect(calc.validatePayment(50000, debt, []), isNull);
  });
}
