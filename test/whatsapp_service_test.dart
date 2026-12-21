import 'package:flutter_test/flutter_test.dart';
import 'package:utang_warung/app/data/models/customer.dart';
import 'package:utang_warung/app/data/models/debt.dart';
import 'package:utang_warung/app/data/models/payment.dart';
import 'package:utang_warung/app/services/debt_calculator.dart';
import 'package:utang_warung/app/services/whatsapp_service.dart';
import 'package:utang_warung/app/utils/formatters.dart';

void main() {
  test('nomor diubah ke format internasional', () {
    expect(WhatsAppService.number('0812-3456-7890'), '6281234567890');
    expect(WhatsAppService.number('+62 812 3456 7890'), '6281234567890');
    expect(WhatsAppService.number('6281234567890'), '6281234567890');
    expect(WhatsAppService.number('123'), isNull);
    expect(WhatsAppService.number(''), isNull);
  });

  test('pesan hanya memuat utang yang belum lunas', () {
    final t = DateTime(2026, 12, 1);
    Debt debt(String id, int amount) => Debt(
        id: id,
        customerId: 'c1',
        amount: amount,
        transactionDate: t,
        dueDate: DateTime(2026, 12, 10),
        createdAt: t,
        updatedAt: t);
    final lunas = Payment(
        id: 'p1',
        debtId: 'd2',
        amount: 20000,
        paymentDate: t,
        createdAt: t,
        updatedAt: t);

    final pesan = WhatsAppService.message(
      customer: Customer(id: 'c1', name: 'Budi', createdAt: t, updatedAt: t),
      debts: [debt('d1', 50000), debt('d2', 20000)],
      payments: [lunas],
      calc: DebtCalculator(),
      now: DateTime(2026, 12, 11),
    );

    expect(pesan, contains('Budi'));
    expect(pesan, contains('sudah lewat'));
    expect(pesan, contains('Total: ${rupiah(50000)}'));
    expect(pesan, isNot(contains(rupiah(20000))));
  });
}
