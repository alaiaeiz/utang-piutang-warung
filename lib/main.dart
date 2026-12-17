import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

void main() {
  runApp(
    GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Utang-Piutang Warung',
      initialRoute: AppRoutes.SPLASH,
      getPages: AppPages.pages,
    ),
  );
}