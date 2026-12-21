
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_sync_service.dart';
import '../../services/local_db_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final isLoading = false.obs;
  final errorMessage = RxnString();

  Future<void> login(
    String email,
    String password,
  ) async {
    await _run(() async {
      await _authService.login(
        email: email,
        password: password,
      );

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw StateError('Pengguna tidak ditemukan.');
      }

      await Get.find<LocalDbService>().switchUser(user.uid);

      Get.offAllNamed(AppRoutes.DASHBOARD);

      _syncInBackground();
    });
  }

  Future<void> register(
    String email,
    String password,
  ) async {
    await _run(() async {
      await _authService.register(
        email: email,
        password: password,
      );

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw StateError('Pengguna tidak ditemukan.');
      }

      await Get.find<LocalDbService>().switchUser(user.uid);

      Get.offAllNamed(AppRoutes.DASHBOARD);

      _syncInBackground();
    });
  }

  Future<void> logout() async {
    final sync = Get.find<FirestoreSyncService>();

    try {
      await sync.sync();
    } catch (e) {
      debugPrint('Logout sync error: $e');
    }

    await _authService.logout();

    await Get.find<LocalDbService>().switchUser(null);

    Get.offAllNamed(AppRoutes.LOGIN);
  }

  void _syncInBackground() {
    Future.microtask(() async {
      try {
        await Get.find<FirestoreSyncService>().sync();
      } catch (e) {
        debugPrint('Background sync error: $e');
      }
    });
  }

  Future<void> _run(
    Future<void> Function() action,
  ) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      await action();
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _translateError(e.code);
    } catch (e) {
      debugPrint('Auth error: $e');
      errorMessage.value =
          'Terjadi kesalahan. Periksa koneksi internet.';
    } finally {
      isLoading.value = false;
    }
  }

  String _translateError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'user-not-found':
      case 'invalid-credential':
        return 'Email atau password salah.';

      case 'wrong-password':
        return 'Password salah.';

      case 'email-already-in-use':
        return 'Email sudah terdaftar.';

      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';

      case 'network-request-failed':
        return 'Periksa koneksi internet.';

      default:
        return 'Gagal memproses permintaan.';
    }
  }
}
