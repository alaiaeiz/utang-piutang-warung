import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/debt.dart';
import '../../routes/app_routes.dart';
import '../../utils/formatters.dart';
import '../auth/auth_controller.dart';
import '../customers/customer_controller.dart';
import '../debts/debt_controller.dart';

const _green = Color(0xFF21745B), _ink = Color(0xFF26332D);
const _muted = Color(0xFF858A84), _border = Color(0xFFE8E3DA);

class DashboardView extends GetView<AuthController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final customers = Get.find<CustomerController>();
    final debts = Get.find<DebtController>();
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(title: const Text('Beranda', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [IconButton(tooltip: 'Riwayat transaksi', icon: const Icon(Icons.history),
          onPressed: () => Get.toNamed(AppRoutes.PAYMENT_LIST)),
          IconButton(tooltip: 'Keluar', icon: const Icon(Icons.logout), onPressed: controller.logout)]),
      body: Obx(() {
        final outstanding = debts.debts.where((d) => debts.remainingOf(d) > 0).toList();
        final total = outstanding.fold<int>(0, (sum, d) => sum + debts.remainingOf(d));
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final upcoming = outstanding.where((d) {
          final due = DateTime(d.dueDate.year, d.dueDate.month, d.dueDate.day);
          return due.difference(today).inDays <= 3;
        }).toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
        return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 30), children: [
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total piutang', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 5), Text(rupiah(total), style: const TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w800)),
            ])),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _SummaryCard(label: 'Pelanggan berutang', value: '${outstanding.map((d) => d.customerId).toSet().length}')),
            const SizedBox(width: 12),
            Expanded(child: _SummaryCard(label: 'Jatuh tempo 3 hari', value: '${upcoming.length}')),
          ]),
          const SizedBox(height: 24),
          const Text('Jatuh tempo dan mendekati jatuh tempo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink)),
          const SizedBox(height: 12),
          if (upcoming.isEmpty)
            _empty()
          else
            ...upcoming.take(5).map((d) {
              final customer = customers.customers.firstWhereOrNull((c) => c.id == d.customerId);
              return Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _border), borderRadius: BorderRadius.circular(16)),
                child: ListTile(onTap: customer == null ? null : () => Get.toNamed(AppRoutes.CUSTOMER_DETAIL, arguments: customer),
                  title: Text(customer?.name ?? 'Pelanggan', style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
                  subtitle: Text('Jatuh tempo ${tanggal(d.dueDate)}', style: const TextStyle(color: _muted)),
                  trailing: Text(rupiah(debts.remainingOf(d)), style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
                ));
            }),
          const SizedBox(height: 20),
          SizedBox(height: 54, child: FilledButton(onPressed: () => Get.toNamed(AppRoutes.CUSTOMERS), child: const Text('Lihat Pelanggan'))),
        ]);
      }),
    );
  }

  Widget _empty() => Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _border), borderRadius: BorderRadius.circular(16)),
    child: const Text('Tidak ada utang yang jatuh tempo atau mendekati jatuh tempo.', style: TextStyle(color: _muted)));
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _border), borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
      const SizedBox(height: 4), Text(value, style: const TextStyle(color: _ink, fontSize: 25, fontWeight: FontWeight.w800)),
    ]));
}
