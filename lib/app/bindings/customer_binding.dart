import 'package:get/get.dart';

import '../data/local/customer_data.dart';
import '../modules/customers/customer_controller.dart';

class CustomerBinding extends Bindings {
  @override
  void dependencies() {
    // permanent: supaya data sementara tidak hilang saat pindah halaman
    if (!Get.isRegistered<CustomerRepository>()) {
      Get.put<CustomerRepository>(InMemoryCustomerRepository(),
          permanent: true);
    }
    Get.lazyPut<CustomerController>(() => CustomerController(), fenix: true);
  }
}
