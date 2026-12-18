import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/customer.dart';
import '../../routes/app_routes.dart';
import 'customer_controller.dart';

class CustomerListView extends GetView<CustomerController> {
  const CustomerListView({super.key});

  Future<void> _confirmDelete(Customer c) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus pelanggan?'),
        content: Text('Data ${c.name} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.delete(c);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pelanggan')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah pelanggan',
        onPressed: () => Get.toNamed(AppRoutes.CUSTOMER_FORM),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.customers.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Belum ada pelanggan.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Get.toNamed(AppRoutes.CUSTOMER_FORM),
                  child: const Text('Tambah sekarang'),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          itemCount: controller.customers.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final c = controller.customers[i];
            return ListTile(
              leading: CircleAvatar(
                child: Text(c.name.isEmpty ? '?' : c.name[0].toUpperCase()),
              ),
              title: Text(c.name),
              subtitle: Text(c.phone.isEmpty ? 'Tanpa nomor HP' : c.phone),
              onTap: () => Get.toNamed(AppRoutes.CUSTOMER_DETAIL, arguments: c),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus',
                onPressed: () => _confirmDelete(c),
              ),
            );
          },
        );
      }),
    );
  }
}
