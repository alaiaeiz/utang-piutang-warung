import 'package:get/get.dart';

import '../bindings/auth_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/register_view.dart';
import '../modules/dashboard/dashboard_view.dart';
import '../modules/splash/splash_view.dart';
import 'app_routes.dart';
import '../bindings/customer_binding.dart';
import '../modules/customers/customer_form_view.dart';
import '../modules/customers/customer_list_view.dart';
import '../modules/customers/customer_detail_view.dart';
import '../modules/debts/debt_form_view.dart';
import '../modules/payments/payment_form_view.dart';
import '../modules/payments/payment_list_view.dart';
import '../bindings/dashboard_binding.dart';
import '../bindings/history_binding.dart';
import '../modules/history/history_view.dart';

abstract class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(name: AppRoutes.SPLASH, page: () => const SplashView()),
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.REGISTER,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.DASHBOARD,
      page: () => const DashboardView(),
      bindings: [AuthBinding(), DashboardBinding()],
    ),
    GetPage(
      name: AppRoutes.HISTORY,
      page: () => const HistoryView(),
      binding: HistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMERS,
      page: () => const CustomerListView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMER_FORM,
      page: () => const CustomerFormView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: AppRoutes.CUSTOMER_DETAIL,
      page: () => const CustomerDetailView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: AppRoutes.DEBT_FORM,
      page: () => const DebtFormView(),
      binding: CustomerBinding(),
    ),
    GetPage(
      name: AppRoutes.PAYMENT_FORM,
      page: () => const PaymentFormView(),
      binding: CustomerBinding(),
    ),
        GetPage(
      name: AppRoutes.PAYMENT_LIST,
      page: () => const PaymentListView(),
      binding: CustomerBinding(),
    ),
  ];
}
