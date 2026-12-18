import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/local/payment_repository.dart';
import '../../data/models/debt.dart';
import '../../data/models/payment.dart';
import '../../services/debt_calculator.dart';
import '../debts/debt_controller.dart';

class PaymentController extends GetxController {
  final PaymentRepository _repo = Get.find<PaymentRepository>();
  final DebtCalculator _calc = Get.find<DebtCalculator>();
  final DebtController _debtCtrl = Get.find<DebtController>();

  final isSaving = false.obs;

  /// null berarti valid. Saat edit, cicilan lama tidak ikut dihitung.
  String? validate(int? amount, Debt debt, {Payment? editing}) {
    final others =
        _debtCtrl.payments.where((p) => p.id != editing?.id).toList();
    return _calc.validatePayment(amount, debt, others);
  }

  Future<bool> addPayment({
    required Debt debt,
    required int amount,
    required DateTime date,
    String note = '',
  }) async {
    isSaving.value = true;
    try {
      await _debtCtrl.load(); // pakai data terbaru
      final error = validate(amount, debt);
      if (error != null) {
        _error(error);
        return false;
      }
      final now = DateTime.now();
      await _repo.add(Payment(
        id: now.microsecondsSinceEpoch.toString(),
        debtId: debt.id,
        amount: amount,
        paymentDate: date,
        note: note.trim(),
        createdAt: now,
        updatedAt: now,
      ));
      await _debtCtrl.load();
      return true;
    } catch (_) {
      _error('Gagal menyimpan cicilan.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updatePayment({
    required Payment existing,
    required Debt debt,
    required int amount,
    required DateTime date,
    String note = '',
  }) async {
    isSaving.value = true;
    try {
      await _debtCtrl.load();
      final error = validate(amount, debt, editing: existing);
      if (error != null) {
        _error(error);
        return false;
      }
      await _repo.update(Payment(
        id: existing.id,
        debtId: existing.debtId,
        amount: amount,
        paymentDate: date,
        note: note.trim(),
        createdAt: existing.createdAt,
        updatedAt: DateTime.now(),
      ));
      await _debtCtrl.load();
      return true;
    } catch (_) {
      _error('Gagal mengubah cicilan.');
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deletePayment(Payment payment) async {
    try {
      await _repo.delete(payment.id);
      await _debtCtrl.load();
      Get.snackbar('Berhasil', 'Cicilan dihapus.',
          snackPosition: SnackPosition.BOTTOM);
    } catch (_) {
      _error('Gagal menghapus cicilan.');
    }
  }

  void _error(String message) {
    Get.snackbar('Terjadi kesalahan', message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100);
  }
}
