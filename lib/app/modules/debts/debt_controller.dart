import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/local/customer_data.dart';
import '../../data/local/debt_repository.dart';
import '../../data/local/payment_repository.dart';
import '../../data/models/debt.dart';
import '../../data/models/payment.dart';
import '../../services/debt_calculator.dart';
import '../../services/notification_service.dart';

class DebtController extends GetxController {
  final DebtRepository _debtRepo = Get.find<DebtRepository>();
  final PaymentRepository _paymentRepo = Get.find<PaymentRepository>();
  final DebtCalculator _calc = Get.find<DebtCalculator>();

  final debts = <Debt>[].obs;
  final payments = <Payment>[].obs;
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
      debts.assignAll(await _debtRepo.getAll());
      payments.assignAll(await _paymentRepo.getAll());
    } catch (_) {
      _error('Gagal memuat data utang.');
    } finally {
      isLoading.value = false;
    }
  }

  List<Debt> debtsOf(String customerId) {
    final list = debts.where((d) => d.customerId == customerId).toList();
    list.sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
    return list;
  }

  int paidOf(Debt d) => _calc.totalPaid(d, payments);
  int remainingOf(Debt d) => _calc.remaining(d, payments);
  DebtStatus statusOf(Debt d) => _calc.status(d, payments);

  int totalRemainingOf(String customerId) => debtsOf(customerId)
      .fold(0, (sum, d) => sum + _calc.remaining(d, payments));

  bool hasOutstanding(String customerId) => totalRemainingOf(customerId) > 0;

  Future<bool> addDebt({
    required String customerId,
    required int amount,
    required String description,
    required DateTime transactionDate,
    required DateTime dueDate,
  }) async {
    isSaving.value = true;
    try {
      final now = DateTime.now();
      final debt = Debt(
        id: now.microsecondsSinceEpoch.toString(),
        customerId: customerId,
        amount: amount,
        description: description.trim(),
        transactionDate: transactionDate,
        dueDate: dueDate,
        createdAt: now,
        updatedAt: now,
      );
      await _debtRepo.add(debt);
      await load();
      await _notifyIfDue(debt);
      return true;
    } catch (_) {
      _error('Gagal menyimpan utang.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateDebt({
    required Debt existing,
    required int amount,
    required String description,
    required DateTime transactionDate,
    required DateTime dueDate,
  }) async {
    isSaving.value = true;
    try {
      if (amount < paidOf(existing)) {
        _error('Nominal tidak boleh di bawah total yang sudah dibayar.');
        return false;
      }
      await _debtRepo.update(Debt(
        id: existing.id,
        customerId: existing.customerId,
        amount: amount,
        description: description.trim(),
        transactionDate: transactionDate,
        dueDate: dueDate,
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      ));
      await load();
      return true;
    } catch (_) {
      _error('Gagal mengubah utang.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteDebt(Debt debt) async {
    await load();
    if (paidOf(debt) > 0) {
      _error('Utang yang sudah punya cicilan tidak bisa dihapus.');
      return;
    }
    try {
      await _debtRepo.delete(debt.id);
      await load();
      Get.snackbar('Berhasil', 'Utang dihapus.',
          snackPosition: SnackPosition.TOP);
    } catch (_) {
      _error('Gagal menghapus utang.');
    }
  }

  Future<void> _notifyIfDue(Debt d) async {
    try {
      final customers = await Get.find<CustomerRepository>().getAll();
      final name =
          customers.firstWhereOrNull((c) => c.id == d.customerId)?.name ??
              'Pelanggan';
      await Get.find<NotificationService>()
          .notifyIfDue(d, name, _calc.remaining(d, payments));
    } catch (_) {}
  }

  void _error(String message) {
    Get.snackbar('Terjadi kesalahan', message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100);
  }
}
