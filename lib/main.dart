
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
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFAF7F2),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF21745B)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFAF7F2),
          foregroundColor: Color(0xFF26332D),
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE8E3DA))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE8E3DA))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF21745B), width: 1.5)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF21745B),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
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
