import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/formatters.dart';
import 'history_controller.dart';
import 'history_entry.dart';
import 'notification_history_view.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Riwayat notifikasi',
            onPressed: () => Get.to(() => const NotificationHistoryView()),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari pelanggan atau keterangan',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => controller.query.value = v,
            ),
          ),
          Obx(() => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    _chip('Semua', null),
                    _chip('Utang', HistoryType.utang),
                    _chip('Cicilan', HistoryType.cicilan),
                  ],
                ),
              )),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.load,
              child: Obx(() {
                if (controller.isLoading.value && controller.entries.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                final error = controller.errorMessage.value;
                if (error != null) {
                  return ListView(children: [
                    const SizedBox(height: 80),
                    Center(child: Text(error)),
                    Center(
                      child: TextButton(
                          onPressed: controller.load,
                          child: const Text('Coba lagi')),
                    ),
                  ]);
                }
                final list = controller.visible;
                if (list.isEmpty) {
                  return ListView(children: const [
                    SizedBox(height: 80),
                    Center(child: Text('Belum ada transaksi.')),
                  ]);
                }
                return ListView.separated(
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) =>
                      i == 0 ? _totals(context, list) : _tile(list[i - 1]),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, HistoryType? type) => ChoiceChip(
        label: Text(label),
        selected: controller.filter.value == type,
        onSelected: (_) => controller.filter.value = type,
      );

  Widget _totals(BuildContext context, List<HistoryEntry> list) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        '${list.length} transaksi · '
        'Utang ${rupiah(controller.totalOf(list, HistoryType.utang))} · '
        'Cicilan ${rupiah(controller.totalOf(list, HistoryType.cicilan))}',
        style: style,
      ),
    );
  }

  Widget _tile(HistoryEntry e) {
    final isDebt = e.type == HistoryType.utang;
    final color = isDebt ? Colors.red.shade700 : Colors.green.shade700;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(isDebt ? Icons.receipt_long : Icons.payments, color: color),
      ),
      title: Text(e.customerName),
      subtitle: Text('${isDebt ? 'Utang' : 'Cicilan'} · ${tanggal(e.date)}'
          '\n${e.description}'),
      isThreeLine: true,
      trailing: Text(
        '${isDebt ? '+' : '−'} ${rupiah(e.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
