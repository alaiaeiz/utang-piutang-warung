
import 'package:get/get.dart';

import '../../data/local/customer_data.dart';
import '../../data/local/debt_repository.dart';
import '../../data/local/payment_repository.dart';

import '../../routes/app_routes.dart';

import '../../services/debt_calculator.dart';
import '../../services/notification_service.dart';
import '../../services/firestore_sync_service.dart';

import 'dashboard_summary.dart';

class DashboardController extends GetxController {
  final CustomerRepository _customers =
      Get.find<CustomerRepository>();

  final DebtRepository _debts =
      Get.find<DebtRepository>();

  final PaymentRepository _payments =
      Get.find<PaymentRepository>();

  final DebtCalculator _calc =
      Get.find<DebtCalculator>();

  final NotificationService _notif =
      Get.find<NotificationService>();

  final FirestoreSyncService _sync =
      Get.find<FirestoreSyncService>();

  final summary = DashboardSummary.empty.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();

    _notif.requestPermission();

    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      // Coba sinkronisasi.
      // Jika offline, data SQLite tetap digunakan.
      try {
        await _sync.sync();
      } catch (_) {
        // Tidak menghentikan pembacaan data lokal.
      }

      final customers = await _customers.getAll();
      final debts = await _debts.getAll();
      final payments = await _payments.getAll();

      summary.value = DashboardSummary.compute(
        customers: customers,
        debts: debts,
        payments: payments,
        calc: _calc,
      );

      await _notif.rescheduleAll(
        customers: customers,
        debts: debts,
        payments: payments,
        calc: _calc,
      );
    } catch (_) {
      errorMessage.value = 'Gagal memuat data lokal.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> open(
    String route, {
    dynamic arguments,
  }) async {
    await Get.toNamed(
      route,
      arguments: arguments,
    );

    await load();
  }

  void openCustomers() {
    open(AppRoutes.CUSTOMERS);
  }

  void openHistory() {
    open(AppRoutes.HISTORY);
  }

  Future<void> testNotification() async {
    if (!_notif.isReady) {
      Get.snackbar(
        'Notifikasi',
        'Notifikasi tidak didukung di perangkat ini.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    await _notif.requestPermission();

    final s = summary.value;

    await _notif.showNow(
      'Pengingat utang',
      s.dueSoon.isEmpty
          ? 'Tidak ada utang yang mendekati jatuh tempo.'
          : '${s.dueSoon.length} utang mendekati/lewat jatuh tempo.',
    );
  }
}
