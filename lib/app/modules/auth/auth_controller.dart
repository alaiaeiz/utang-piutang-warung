
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_sync_service.dart';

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

      Get.offAllNamed(AppRoutes.DASHBOARD);

      _syncInBackground();
    });
  }

  Future<void> logout() async {
    await _authService.logout();

    Get.offAllNamed(AppRoutes.LOGIN);
  }

  void _syncInBackground() {
    unawaited(
      Get.find<FirestoreSyncService>()
          .sync()
          .catchError((Object error) {
        // Data lokal tetap tersedia jika sinkronisasi gagal.
      }),
    );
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
    } catch (_) {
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
