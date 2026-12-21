import 'package:get/get.dart';

import '../../data/local/customer_data.dart';
import '../../data/local/debt_repository.dart';
import '../../data/local/payment_repository.dart';
import 'history_entry.dart';

class HistoryController extends GetxController {
  final CustomerRepository _customers = Get.find<CustomerRepository>();
  final DebtRepository _debts = Get.find<DebtRepository>();
  final PaymentRepository _payments = Get.find<PaymentRepository>();

  final entries = <HistoryEntry>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  /// null = semua jenis.
  final filter = Rxn<HistoryType>();
  final query = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      entries.assignAll(HistoryEntry.build(
        customers: await _customers.getAll(),
        debts: await _debts.getAll(),
        payments: await _payments.getAll(),
      ));
    } catch (_) {
      errorMessage.value = 'Gagal memuat riwayat.';
    } finally {
      isLoading.value = false;
    }
  }

  List<HistoryEntry> get visible {
    final q = query.value.trim().toLowerCase();
    return entries
        .where((e) => filter.value == null || e.type == filter.value)
        .where((e) =>
            q.isEmpty ||
            e.customerName.toLowerCase().contains(q) ||
            e.description.toLowerCase().contains(q))
        .toList();
  }

  int totalOf(List<HistoryEntry> list, HistoryType type) => list
      .where((e) => e.type == type)
      .fold(0, (sum, e) => sum + e.amount);
}
