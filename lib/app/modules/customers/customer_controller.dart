import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/local/customer_data.dart';
import '../../data/models/customer.dart';
import '../debts/debt_controller.dart';

class CustomerController extends GetxController {
  final CustomerRepository _repo = Get.find<CustomerRepository>();

  final customers = <Customer>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final list = await _repo.getAll();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      customers.assignAll(list);
    } catch (_) {
      _error('Gagal memuat data pelanggan.');
    } finally {
      isLoading.value = false;
    }
  }

  /// existing == null berarti tambah baru, selain itu edit.
  Future<bool> save({
    Customer? existing,
    required String name,
    String phone = '',
    String address = '',
  }) async {
    isSaving.value = true;
    try {
      final now = DateTime.now();
      if (existing == null) {
        await _repo.add(
          Customer(
            id: now.microsecondsSinceEpoch.toString(),
            name: name.trim(),
            phone: phone.trim(),
            address: address.trim(),
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        await _repo.update(
          Customer(
            id: existing.id,
            name: name.trim(),
            phone: phone.trim(),
            address: address.trim(),
            createdAt: existing.createdAt,
            updatedAt: now,
          ),
        );
      }
      await load();
      return true;
    } catch (_) {
      _error('Gagal menyimpan pelanggan.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> delete(Customer customer) async {
    // Pelanggan yang masih punya sisa utang tidak boleh dihapus.
    final debtCtrl = Get.find<DebtController>();
    await debtCtrl.load();
    if (debtCtrl.hasOutstanding(customer.id)) {
      _error('Pelanggan masih punya utang, tidak bisa dihapus.');
      return;
    }
    try {
      await _repo.delete(customer.id);
      await load();
      Get.snackbar(
        'Berhasil',
        '${customer.name} dihapus.',
        snackPosition: SnackPosition.TOP,
      );
    } catch (_) {
      _error('Gagal menghapus pelanggan.');
    }
  }

  void _error(String message) {
    Get.snackbar(
      'Terjadi kesalahan',
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.red.shade100,
    );
  }
}
