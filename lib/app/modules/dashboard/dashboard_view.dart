import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../utils/formatters.dart';
import '../auth/auth_controller.dart';
import 'dashboard_controller.dart';
import 'dashboard_summary.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            tooltip: 'Tes notifikasi',
            onPressed: controller.testNotification,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () => Get.find<AuthController>().logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: Obx(() {
          final s = controller.summary.value;
          final error = controller.errorMessage.value;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (controller.isLoading.value)
                const LinearProgressIndicator(),
              if (error != null)
                Card(
                  color: Colors.red.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(error),
                    trailing: TextButton(
                        onPressed: controller.load,
                        child: const Text('Coba lagi')),
                  ),
                ),
              _TotalCard(summary: s),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.people_outline,
                      label: 'Pelanggan',
                      value: '${s.customerCount}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.receipt_long_outlined,
                      label: 'Utang aktif',
                      value: '${s.activeDebtCount}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.warning_amber_outlined,
                      label: 'Lewat tempo',
                      value: '${s.overdueCount}',
                      color: s.overdueCount > 0 ? Colors.red : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: controller.openCustomers,
                      icon: const Icon(Icons.people),
                      label: const Text('Pelanggan'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: controller.openHistory,
                      icon: const Icon(Icons.history),
                      label: const Text('Riwayat'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Mendekati jatuh tempo',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (s.dueSoon.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.check_circle_outline),
                    title: Text('Tidak ada utang yang mendekati jatuh tempo.'),
                  ),
                )
              else
                ...s.dueSoon.map((item) => _DueTile(item: item)),
            ],
          );
        }),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.summary});
  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total piutang',
                style: TextStyle(color: scheme.onPrimaryContainer)),
            const SizedBox(height: 4),
            Text(
              rupiah(summary.totalReceivable),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.bold)),
            Text(label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _DueTile extends StatelessWidget {
  const _DueTile({required this.item});
  final DueItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.isOverdue ? Colors.red : Colors.orange.shade800;
    final customer = item.customer;
    return Card(
      child: ListTile(
        leading: Icon(
          item.isOverdue ? Icons.error_outline : Icons.schedule,
          color: color,
        ),
        title: Text(item.customerName),
        subtitle: Text(
            '${item.dueLabel} · ${tanggal(item.debt.dueDate)}'
            '${item.debt.description.isEmpty ? '' : '\n${item.debt.description}'}'),
        isThreeLine: item.debt.description.isNotEmpty,
        trailing: Text(
          rupiah(item.remaining),
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
        onTap: customer == null
            ? null
            : () => Get.find<DashboardController>()
                .open(AppRoutes.CUSTOMER_DETAIL, arguments: customer),
      ),
    );
  }
}
