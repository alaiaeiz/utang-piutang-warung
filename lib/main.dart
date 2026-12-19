import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/data/local/customer_data.dart';
import 'app/data/local/debt_repository.dart';
import 'app/data/local/payment_repository.dart';
import 'app/data/local/sqlite_repositories.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/services/local_db_service.dart';
import 'app/services/notification_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initLocalServices();

  runApp(
    GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Utang-Piutang Warung',
      initialRoute: AppRoutes.SPLASH,
      getPages: AppPages.pages,
    ),
  );
}

/// Database lokal dan notifikasi disiapkan sebelum halaman pertama.
/// Repository SQLite didaftarkan permanen, jadi CustomerBinding
/// otomatis memakainya (bukan versi in-memory).
Future<void> initLocalServices() async {
  final db = await Get.putAsync(() => LocalDbService().init(), permanent: true);
  Get.put<CustomerRepository>(SqliteCustomerRepository(db), permanent: true);
  Get.put<DebtRepository>(SqliteDebtRepository(db), permanent: true);
  Get.put<PaymentRepository>(SqlitePaymentRepository(db), permanent: true);
  await Get.putAsync(() => NotificationService().init(), permanent: true);
}
