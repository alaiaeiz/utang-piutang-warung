import 'package:get/get.dart';

import '../modules/splash/splash_view.dart';
import 'app_routes.dart';

abstract class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashView(),
    ),
  ];
}