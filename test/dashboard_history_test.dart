import 'package:flutter_test/flutter_test.dart';
import 'package:utang_warung/app/data/models/customer.dart';
import 'package:utang_warung/app/data/models/debt.dart';
import 'package:utang_warung/app/data/models/payment.dart';
import 'package:utang_warung/app/modules/dashboard/dashboard_summary.dart';
import 'package:utang_warung/app/modules/history/history_entry.dart';
import 'package:utang_warung/app/services/debt_calculator.dart';
import 'package:utang_warung/app/services/notification_service.dart';

void main() {
  final calc = DebtCalculator();
  final now = DateTime(2026, 12, 20, 10);

  Customer customer(String id, String name) => Customer(
      id: id, name: name, createdAt: now, updatedAt: now);

  Debt debt(String id, String customerId, int amount, DateTime due,
          {DateTime? date}) =>
      Debt(
        id: id,
        customerId: customerId,
        amount: amount,
        transactionDate: date ?? DateTime(2026, 12, 1),
        dueDate: due,
        createdAt: now,
        updatedAt: now,
      );

  Payment pay(String id, String debtId, int amount, DateTime date) => Payment(
        id: id,
        debtId: debtId,
        amount: amount,
        paymentDate: date,
        createdAt: now,
        updatedAt: now,
      );

  final customers = [customer('c1', 'Budi'), customer('c2', 'Sari')];
  final debts = [
    debt('d1', 'c1', 100000, DateTime(2026, 12, 18)), // lewat 2 hari
    debt('d2', 'c1', 50000, DateTime(2026, 12, 20)), // hari ini
    debt('d3', 'c2', 30000, DateTime(2026, 12, 22)), // 2 hari lagi
    debt('d4', 'c2', 20000, DateTime(2027, 1, 30)), // masih lama
    debt('d5', 'c2', 10000, DateTime(2026, 12, 19)), // lunas
  ];
  final payments = [
    pay('p1', 'd1', 40000, DateTime(2026, 12, 10)),
    pay('p2', 'd5', 10000, DateTime(2026, 12, 15)),
  ];

  group('DashboardSummary', () {
    final s = DashboardSummary.compute(
      customers: customers,
      debts: debts,
      payments: payments,
      calc: calc,
      now: now,
    );

    test('total piutang = jumlah sisa semua utang', () {
      expect(s.totalReceivable, 60000 + 50000 + 30000 + 20000);
    });

    test('jumlah pelanggan, utang aktif, dan lewat tempo', () {
      expect(s.customerCount, 2);
      expect(s.activeDebtCount, 4);
      expect(s.overdueCount, 1);
    });

    test('mendekati jatuh tempo: urut paling mendesak, tanpa yang lunas', () {
      expect(s.dueSoon.map((e) => e.debt.id), ['d1', 'd2', 'd3']);
      expect(s.dueSoon.first.daysLeft, -2);
      expect(s.dueSoon.first.remaining, 60000);
      expect(s.dueSoon[1].dueLabel, 'Jatuh tempo hari ini');
      expect(s.dueSoon.first.customerName, 'Budi');
    });

    test('data kosong', () {
      final e = DashboardSummary.compute(
          customers: [], debts: [], payments: [], calc: calc, now: now);
      expect(e.totalReceivable, 0);
      expect(e.dueSoon, isEmpty);
    });
  });

  group('HistoryEntry.build', () {
    final list = HistoryEntry.build(
        customers: customers, debts: debts, payments: payments);

    test('menggabungkan utang dan cicilan', () {
      expect(list.where((e) => e.type == HistoryType.utang).length, 5);
      expect(list.where((e) => e.type == HistoryType.cicilan).length, 2);
    });

    test('terbaru di atas dan nama pelanggan cicilan ditemukan', () {
      expect(list.first.type, HistoryType.cicilan);
      expect(list.first.date, DateTime(2026, 12, 15));
      expect(list.first.customerName, 'Sari');
    });

    test('pelanggan yang sudah dihapus tetap tampil', () {
      final l = HistoryEntry.build(
          customers: [], debts: [debts.first], payments: []);
      expect(l.single.customerName, '(pelanggan dihapus)');
    });
  });

  group('NotificationService.buildReminders', () {
    final r = NotificationService.buildReminders(
      customers: customers,
      debts: debts,
      payments: payments,
      calc: calc,
      now: now,
    );

    test('hanya jadwal di masa depan untuk utang belum lunas', () {
      // d1 & d2 sudah lewat; d3: H-1 dan hari H; d4: H-1 dan hari H.
      expect(r.length, 4);
      expect(r.every((e) => e.when.isAfter(now)), isTrue);
      expect(r.first.when, DateTime(2026, 12, 21, 8));
      expect(r.first.body, contains('Sari'));
    });

    test('id notifikasi unik', () {
      expect(r.map((e) => e.id).toSet().length, r.length);
    });
  });
}
