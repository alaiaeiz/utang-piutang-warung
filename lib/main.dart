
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
import 'app/services/firestore_sync_service.dart';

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


Future<void> initLocalServices() async {
  // 1. Inisialisasi SQLite.
  final db = await Get.putAsync(
    () => LocalDbService().init(),
    permanent: true,
  );

  // 2. Inisialisasi Firestore Sync.
  final sync = Get.put(
    FirestoreSyncService(db),
    permanent: true,
  );

  // 3. Inisialisasi Customer Repository.
  Get.put<CustomerRepository>(
    SqliteCustomerRepository(db, sync),
    permanent: true,
  );

  // 4. Inisialisasi Debt Repository.
  Get.put<DebtRepository>(
    SqliteDebtRepository(db, sync),
    permanent: true,
  );

  // 5. Inisialisasi Payment Repository.
  Get.put<PaymentRepository>(
    SqlitePaymentRepository(db, sync),
    permanent: true,
  );

  // 6. Inisialisasi notifikasi.
  await Get.putAsync(
    () => NotificationService().init(),
    permanent: true,
  );
}
