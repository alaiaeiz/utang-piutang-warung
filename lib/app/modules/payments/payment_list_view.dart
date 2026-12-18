import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/debt.dart';
import '../../data/models/payment.dart';
import '../../routes/app_routes.dart';
import '../../utils/formatters.dart';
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
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) await Get.find<PaymentController>().deletePayment(p);
  }

  @override
  Widget build(BuildContext context) {
    final debtCtrl = Get.find<DebtController>();
    final String debtId = (Get.arguments as Debt).id;

    return Obx(() {
      final debt = debtCtrl.debts.firstWhereOrNull((d) => d.id == debtId);
      if (debt == null) {
        return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Utang tidak ditemukan.')));
      }
      final payments = debtCtrl.payments.where((p) => p.debtId == debtId).toList()
        ..sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

      return Scaffold(
        appBar: AppBar(title: const Text('Riwayat Cicilan')),
        body: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: ListTile(
                title: const Text('Sisa utang'),
                subtitle: Text(
                    'Awal ${rupiah(debt.amount)} · Dibayar ${rupiah(debtCtrl.paidOf(debt))}'),
                trailing: Text(rupiah(debtCtrl.remainingOf(debt)),
                    style: Theme.of(context).textTheme.titleLarge),
              ),
            ),
            Expanded(
              child: payments.isEmpty
                  ? const Center(child: Text('Belum ada cicilan.'))
                  : ListView.separated(
                      itemCount: payments.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final p = payments[i];
                        return ListTile(
                          title: Text(rupiah(p.amount)),
                          subtitle: Text(
                              '${tanggal(p.paymentDate)}${p.note.isEmpty ? '' : ' · ${p.note}'}'),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) {
                              if (v == 'edit') {
                                Get.toNamed(AppRoutes.PAYMENT_FORM,
                                    arguments: p);
                              } else {
                                _confirmDelete(p);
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
          ],
        ),
      );
    });
  }
}
