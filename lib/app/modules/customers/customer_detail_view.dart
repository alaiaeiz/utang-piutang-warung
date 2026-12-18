import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/customer.dart';
import '../../data/models/debt.dart';
import '../../routes/app_routes.dart';
import '../../services/debt_calculator.dart';
import '../../utils/formatters.dart';
import '../debts/debt_controller.dart';
import 'customer_controller.dart';

class CustomerDetailView extends StatelessWidget {
  const CustomerDetailView({super.key});

  Future<void> _confirmDeleteDebt(Debt d) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus utang?'),
        content: Text('Utang ${rupiah(d.amount)} akan dihapus.'),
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
    if (ok == true) await Get.find<DebtController>().deleteDebt(d);
  }

  void _showActions(Debt d, DebtStatus status) {
    final hasPayments = Get.find<DebtController>().paidOf(d) > 0;
    Get.bottomSheet(
      SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(status == DebtStatus.lunas
                  ? 'Catat cicilan (sudah lunas)'
                  : 'Catat cicilan'),
              enabled: status != DebtStatus.lunas,
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.PAYMENT_FORM, arguments: d);
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Riwayat cicilan'),
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.PAYMENT_LIST, arguments: d);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit utang'),
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.DEBT_FORM, arguments: d);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Hapus utang'),
              subtitle: hasPayments
                  ? const Text('Hanya untuk utang yang belum punya cicilan')
                  : null,
              enabled: !hasPayments,
              onTap: () {
                Get.back();
                _confirmDeleteDebt(d);
              },
            ),
          ],
        ),
      ),
      backgroundColor: Get.theme.canvasColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerCtrl = Get.find<CustomerController>();
    final debtCtrl = Get.find<DebtController>();
    final String id = (Get.arguments as Customer).id;

    return Obx(() {
      final customer = customerCtrl.customers.firstWhereOrNull((c) => c.id == id);
      if (customer == null) {
        return Scaffold(
            appBar: AppBar(), body: const Center(child: Text('Pelanggan tidak ditemukan.')));
      }
      final debts = debtCtrl.debtsOf(id);

      return Scaffold(
        appBar: AppBar(
          title: Text(customer.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit pelanggan',
              onPressed: () =>
                  Get.toNamed(AppRoutes.CUSTOMER_FORM, arguments: customer),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Get.toNamed(AppRoutes.DEBT_FORM, arguments: id),
          icon: const Icon(Icons.add),
          label: const Text('Catat Utang'),
        ),
        body: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total sisa utang'),
                          Text(rupiah(debtCtrl.totalRemainingOf(id)),
                              style: Theme.of(context).textTheme.headlineSmall),
                          if (customer.phone.isNotEmpty) Text(customer.phone),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: debts.isEmpty
                  ? const Center(child: Text('Belum ada utang.'))
                  : ListView.separated(
                      itemCount: debts.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final d = debts[i];
                        final status = debtCtrl.statusOf(d);
                        return ListTile(
                          title: Text(
                            rupiah(debtCtrl.remainingOf(d)),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          subtitle: Text(
                              'Sisa utang · Awal ${rupiah(d.amount)} · Dibayar ${rupiah(debtCtrl.paidOf(d))}\nJatuh tempo ${tanggal(d.dueDate)}'
                              '${d.description.isEmpty ? '' : '\n${d.description}'}'),
                          isThreeLine: true,
                          onTap: () => _showActions(d, status),
                          trailing: _StatusChip(status),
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

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final DebtStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      DebtStatus.lunas => ('Lunas', Colors.green),
      DebtStatus.belumLunas => ('Belum Lunas', Colors.orange),
      DebtStatus.jatuhTempo => ('Jatuh Tempo', Colors.red),
    };
    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
      visualDensity: VisualDensity.compact,
    );
  }
}
