import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../auth/auth_controller.dart';
import '../../routes/app_routes.dart';

class DashboardView extends GetView<AuthController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: controller.logout,
          ),
        ],
      ),
      body: Center(
        child: FilledButton(
          onPressed: () => Get.toNamed(AppRoutes.CUSTOMERS),
          child: const Text('Pelanggan'),
        ),
      ),
    );
  }
}
