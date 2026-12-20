
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/local/customer_data.dart';
import '../../data/models/customer.dart';

import '../../services/firestore_sync_service.dart';

import '../debts/debt_controller.dart';

class CustomerController extends GetxController {
  final CustomerRepository _repo =
      Get.find<CustomerRepository>();

  final FirestoreSyncService _sync =
      Get.find<FirestoreSyncService>();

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

      list.sort(
        (a, b) => a.name
            .toLowerCase()
            .compareTo(b.name.toLowerCase()),
      );

      customers.assignAll(list);
    } catch (_) {
      _error('Gagal memuat data pelanggan.');
    } finally {
      isLoading.value = false;
    }
  }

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

      _syncInBackground();

      return true;
    } catch (_) {
      _error('Gagal menyimpan pelanggan.');

      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> delete(Customer customer) async {
    // Pelanggan yang masih memiliki sisa utang
    // tidak boleh dihapus.
    final debtCtrl = Get.find<DebtController>();

    await debtCtrl.load();

    if (debtCtrl.hasOutstanding(customer.id)) {
      _error(
        'Pelanggan masih punya utang, tidak bisa dihapus.',
      );

      return;
    }

    try {
      await _repo.delete(customer.id);

      await load();

      _syncInBackground();

      Get.snackbar(
        'Berhasil',
        '${customer.name} dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      _error('Gagal menghapus pelanggan.');
    }
  }

  void _syncInBackground() {
    unawaited(
      _sync.sync().catchError((Object error) {
        // Perubahan tetap tersimpan di SQLite.
        // Sinkronisasi dapat dicoba kembali nanti.
      }),
    );
  }

  void _error(String message) {
    Get.snackbar(
      'Terjadi kesalahan',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
    );
  }
}
