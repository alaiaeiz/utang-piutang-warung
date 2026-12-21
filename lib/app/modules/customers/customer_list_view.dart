import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/customer.dart';
import '../../routes/app_routes.dart';
import 'customer_controller.dart';

const _green = Color(0xFF21745B), _ink = Color(0xFF26332D), _muted = Color(0xFF858A84);
const _background = Color(0xFFFAF7F2), _border = Color(0xFFE8E3DA);

class CustomerListView extends GetView<CustomerController> {
  const CustomerListView({super.key});

  Future<void> _confirmDelete(Customer c) async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: const Text('Hapus pelanggan?'),
      content: Text('Data ${c.name} akan dihapus.'),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: const Text('Batal')),
        TextButton(onPressed: () => Get.back(result: true), child: const Text('Hapus')),
      ],
    ));
    if (ok == true) await controller.delete(c);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    appBar: AppBar(backgroundColor: _background, foregroundColor: _ink, elevation: 0,
      title: const Text('Daftar Pelanggan', style: TextStyle(fontWeight: FontWeight.w700))),
    floatingActionButton: FloatingActionButton.extended(
      backgroundColor: _green, foregroundColor: Colors.white,
      onPressed: () => Get.toNamed(AppRoutes.CUSTOMER_FORM),
      icon: const Icon(Icons.add), label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.w600))),
    body: Obx(() {
      if (controller.isLoading.value) return const Center(child: CircularProgressIndicator(color: _green));
      if (controller.customers.isEmpty) return Center(child: Padding(
        padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.all(20), decoration: const BoxDecoration(color: Color(0xFFE2EEE8), shape: BoxShape.circle),
            child: const Icon(Icons.people_outline, size: 38, color: _green)),
          const SizedBox(height: 18),
          const Text('Belum ada pelanggan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink)),
          const SizedBox(height: 6),
          const Text('Tambahkan pelanggan untuk mulai mencatat utang.', textAlign: TextAlign.center, style: TextStyle(color: _muted)),
          const SizedBox(height: 18),
          FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
            onPressed: () => Get.toNamed(AppRoutes.CUSTOMER_FORM), icon: const Icon(Icons.add), label: const Text('Tambah pelanggan')),
        ]),
      ));
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), itemCount: controller.customers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final c = controller.customers[i];
          return Material(color: Colors.white, borderRadius: BorderRadius.circular(18), child: InkWell(
            borderRadius: BorderRadius.circular(18), onTap: () => Get.toNamed(AppRoutes.CUSTOMER_DETAIL, arguments: c),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: _border)),
              child: Row(children: [
                CircleAvatar(radius: 25, backgroundColor: const Color(0xFFE2EEE8),
                  child: Text(c.name.isEmpty ? '?' : c.name[0].toUpperCase(), style: const TextStyle(color: _green, fontSize: 18, fontWeight: FontWeight.w700))),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
                  const SizedBox(height: 4),
                  Text(c.phone.isEmpty ? 'Tanpa nomor HP' : c.phone, style: const TextStyle(fontSize: 13, color: _muted)),
                ])),
                IconButton(tooltip: 'Hapus pelanggan', visualDensity: VisualDensity.compact,
                  onPressed: () => _confirmDelete(c), icon: const Icon(Icons.delete_outline, color: _muted, size: 21)),
                const Icon(Icons.chevron_right, color: _muted),
              ]),
            ),
          ));
        },
      );
    }),
  );
}
