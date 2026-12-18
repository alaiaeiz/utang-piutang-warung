import 'package:get/get.dart';

import '../data/local/customer_data.dart';
import '../data/local/debt_repository.dart';
import '../data/local/payment_repository.dart';
import '../modules/customers/customer_controller.dart';
import '../modules/debts/debt_controller.dart';
import '../modules/payments/payment_controller.dart';
import '../services/debt_calculator.dart';

/// Dipakai semua halaman pelanggan, utang, dan cicilan.
class CustomerBinding extends Bindings {
  @override
  void dependencies() {
    // permanent: supaya data sementara tidak hilang saat pindah halaman
    if (!Get.isRegistered<CustomerRepository>()) {
      Get.put<CustomerRepository>(
        InMemoryCustomerRepository(),
        permanent: true,
      );
    }
    if (!Get.isRegistered<DebtRepository>()) {
      Get.put<DebtRepository>(InMemoryDebtRepository(), permanent: true);
    }
    if (!Get.isRegistered<PaymentRepository>()) {
      Get.put<PaymentRepository>(InMemoryPaymentRepository(), permanent: true);
    }
    Get.lazyPut<DebtCalculator>(() => DebtCalculator(), fenix: true);
    Get.lazyPut<CustomerController>(() => CustomerController(), fenix: true);
    Get.lazyPut<DebtController>(() => DebtController(), fenix: true);
    Get.lazyPut<PaymentController>(() => PaymentController(), fenix: true);
  }
}
