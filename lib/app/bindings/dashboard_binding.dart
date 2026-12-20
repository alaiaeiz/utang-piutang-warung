import 'package:get/get.dart';

import '../modules/dashboard/dashboard_controller.dart';
import '../services/debt_calculator.dart';

/// Repository SQLite dan NotificationService sudah didaftarkan di main.dart.
class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DebtCalculator>(() => DebtCalculator(), fenix: true);
    Get.lazyPut<DashboardController>(() => DashboardController());
  }
}
