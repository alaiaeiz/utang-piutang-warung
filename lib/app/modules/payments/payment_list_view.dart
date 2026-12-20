import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/debt.dart';
import '../../data/models/payment.dart';
import '../../routes/app_routes.dart';
import '../../utils/formatters.dart';
import '../customers/customer_controller.dart';
import '../debts/debt_controller.dart';
import 'payment_controller.dart';

class PaymentListView extends StatelessWidget {
  const PaymentListView({super.key});

  Future<void> _confirmDelete(Payment p) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus cicilan?'),
        content: Text('Cicilan ${rupiah(p.amount)} akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Batal')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) await Get.find<PaymentController>().deletePayment(p);
  }

  @override
  Widget build(BuildContext context) {
    final debtCtrl = Get.find<DebtController>();
    final args = Get.arguments;
    if (args is! Debt) return _allTransactions(debtCtrl);

    final debtId = args.id;
    return Obx(() {
      final debt = debtCtrl.debts.firstWhereOrNull((d) => d.id == debtId);
      if (debt == null) {
        return Scaffold(appBar: AppBar(), body: const Center(child: Text('Utang tidak ditemukan.')));
      }
      final payments = debtCtrl.payments.where((p) => p.debtId == debtId).toList()
        ..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
      return Scaffold(
        appBar: AppBar(title: const Text('Riwayat Cicilan')),
        body: Column(children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              title: const Text('Sisa utang'),
              subtitle: Text('Awal ${rupiah(debt.amount)} · Dibayar ${rupiah(debtCtrl.paidOf(debt))}'),
              trailing: Text(rupiah(debtCtrl.remainingOf(debt)), style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          Expanded(
            child: payments.isEmpty
                ? const Center(child: Text('Belum ada cicilan.'))
                : ListView.separated(
                    itemCount: payments.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final payment = payments[i];
                      return ListTile(
                        title: Text(rupiah(payment.amount)),
                        subtitle: Text('${tanggal(payment.paymentDate)}${payment.note.isEmpty ? '' : ' · ${payment.note}'}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'edit') {
                              Get.toNamed(AppRoutes.PAYMENT_FORM, arguments: payment);
                            } else {
                              _confirmDelete(payment);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ]),
      );
    });
  }

  Widget _allTransactions(DebtController debtCtrl) {
    final customers = Get.find<CustomerController>();
    return Obx(() {
      final items = <_TransactionItem>[];
      for (final debt in debtCtrl.debts) {
        final customer = customers.customers.firstWhereOrNull((c) => c.id == debt.customerId);
        items.add(_TransactionItem(
          name: customer?.name ?? 'Pelanggan', amount: debt.amount,
          date: debt.transactionDate, type: 'Utang', note: debt.description,
        ));
      }
      for (final payment in debtCtrl.payments) {
        final debt = debtCtrl.debts.firstWhereOrNull((d) => d.id == payment.debtId);
        final customer = debt == null ? null : customers.customers.firstWhereOrNull((c) => c.id == debt.customerId);
        items.add(_TransactionItem(
          name: customer?.name ?? 'Pelanggan', amount: payment.amount,
          date: payment.paymentDate, type: 'Cicilan', note: payment.note,
        ));
      }
      items.sort((a, b) => b.date.compareTo(a.date));
      return Scaffold(
        appBar: AppBar(title: const Text('Riwayat Transaksi')),
        body: items.isEmpty
            ? const Center(child: Text('Belum ada transaksi.'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final item = items[i];
                  return Card(
                    child: ListTile(
                      title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${tanggal(item.date)}${item.note.isEmpty ? '' : '\n${item.note}'}'),
                      isThreeLine: item.note.isNotEmpty,
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(rupiah(item.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(item.type, style: TextStyle(color: item.type == 'Cicilan' ? Colors.green.shade700 : Colors.brown)),
                        ],
                      ),
                    ),
                  );
                },
              ),
      );
    });
  }
}

class _TransactionItem {
  const _TransactionItem({required this.name, required this.amount, required this.date, required this.type, required this.note});
  final String name;
  final int amount;
  final DateTime date;
  final String type;
  final String note;
}
