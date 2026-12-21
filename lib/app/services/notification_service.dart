import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/models/customer.dart';
import '../data/models/debt.dart';
import '../data/models/payment.dart';
import '../utils/formatters.dart';
import 'debt_calculator.dart';
import 'local_db_service.dart';

/// Satu pengingat yang akan dijadwalkan.
class DueReminder {
  final int id;
  final DateTime when;
  final String title;
  final String body;

  const DueReminder(this.id, this.when, this.title, this.body);
}

/// Notifikasi jatuh tempo (fitur perangkat).
/// Pengingat dikirim pukul 08.00 sehari sebelum dan pada hari jatuh tempo.
class NotificationService extends GetxService {
  static const reminderHour = 8;

  /// Android membatasi jumlah alarm per aplikasi, jadi dibatasi.
  static const maxReminders = 200;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'jatuh_tempo',
      'Jatuh tempo utang',
      channelDescription: 'Pengingat utang pelanggan yang jatuh tempo',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get isReady => _ready;

  Future<NotificationService> init() async {
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(_localLocation());
      await _plugin.initialize(const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ));
      _ready = true;
    } catch (e) {
      // Platform tanpa dukungan notifikasi: aplikasi tetap jalan.
      debugPrint('Notifikasi tidak aktif: $e');
    }
    return this;
  }

  /// Android 13+ butuh izin POST_NOTIFICATIONS.
  Future<void> requestPermission() async {
    if (!_ready) return;
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Hapus semua jadwal lama lalu jadwalkan ulang dari data terbaru.
  Future<int> rescheduleAll({
    required List<Customer> customers,
    required List<Debt> debts,
    required List<Payment> payments,
    required DebtCalculator calc,
  }) async {
    if (!_ready) return 0;
    final reminders = buildReminders(
      customers: customers,
      debts: debts,
      payments: payments,
      calc: calc,
      now: DateTime.now(),
    );
    try {
      // Hanya jadwal; notifikasi yang sudah tampil tetap ada.
      await _plugin.cancelAllPendingNotifications();
      for (final r in reminders) {
        await _plugin.zonedSchedule(
          r.id,
          r.title,
          r.body,
          tz.TZDateTime.from(r.when, tz.local),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      return reminders.length;
    } catch (e) {
      debugPrint('Gagal menjadwalkan notifikasi: $e');
      return 0;
    }
  }

  static const _logTable = 'notification_logs';
  Database get _db => Get.find<LocalDbService>().db;

  Future<void> _ensureLog() => _db.execute(
      'CREATE TABLE IF NOT EXISTS $_logTable ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, '
      'body TEXT NOT NULL, created_at TEXT NOT NULL)');

  /// Tampilkan notifikasi sekarang dan catat ke riwayat.
  Future<void> notify(int id, String title, String body) async {
    try {
      await _ensureLog();
      await _db.insert(_logTable, {
        'title': title,
        'body': body,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Gagal mencatat riwayat notifikasi: $e');
    }
    if (_ready) await _plugin.show(id, title, body, _details);
  }

  /// Dipanggil setelah utang disimpan: jika sudah atau hari ini jatuh tempo
  /// dan belum lunas, beri tahu langsung.
  Future<void> notifyIfDue(Debt d, String customerName, int remaining) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(d.dueDate.year, d.dueDate.month, d.dueDate.day);
    if (remaining <= 0 || due.isAfter(today)) return;
    final late = due.isBefore(today);
    await notify(
      d.id.hashCode & 0x7fffffff,
      late ? 'Utang melewati jatuh tempo' : 'Jatuh tempo hari ini',
      'Utang $customerName sisa ${rupiah(remaining)} '
      '${late ? 'sudah melewati jatuh tempo.' : 'jatuh tempo hari ini.'}',
    );
  }

  Future<List<Map<String, Object?>>> history() async {
    await _ensureLog();
    return _db.query(_logTable, orderBy: 'id DESC');
  }

  Future<void> clearHistory() async {
    await _ensureLog();
    await _db.delete(_logTable);
  }

  /// Notifikasi langsung, untuk demo/uji coba.
  Future<void> showNow(String title, String body) async {
    if (!_ready) return;
    await _plugin.show(999999, title, body, _details);
  }

  /// Daftar pengingat masa depan untuk utang yang belum lunas.
  /// Dipisah agar bisa dites tanpa perangkat.
  static List<DueReminder> buildReminders({
    required List<Customer> customers,
    required List<Debt> debts,
    required List<Payment> payments,
    required DebtCalculator calc,
    required DateTime now,
  }) {
    final names = {for (final c in customers) c.id: c.name};
    final result = <DueReminder>[];
    var id = 0;

    final open = debts.where((d) => calc.remaining(d, payments) > 0).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    for (final d in open) {
      final name = names[d.customerId] ?? 'Pelanggan';
      final sisa = rupiah(calc.remaining(d, payments));
      final dueDay = DateTime(
          d.dueDate.year, d.dueDate.month, d.dueDate.day, reminderHour);
      final dayBefore = DateTime(
          d.dueDate.year, d.dueDate.month, d.dueDate.day - 1, reminderHour);

      if (dayBefore.isAfter(now)) {
        result.add(DueReminder(id, dayBefore, 'Besok jatuh tempo',
            'Utang $name sisa $sisa jatuh tempo besok.'));
      }
      id++;
      if (dueDay.isAfter(now)) {
        result.add(DueReminder(id, dueDay, 'Jatuh tempo hari ini',
            'Utang $name sisa $sisa jatuh tempo hari ini.'));
      }
      id++;
      if (result.length >= maxReminders) break;
    }
    return result.take(maxReminders).toList();
  }

  /// Zona waktu perangkat ditebak dari offset (WIB/WITA/WIT diutamakan).
  tz.Location _localLocation() {
    final offset = DateTime.now().timeZoneOffset;
    const indonesia = {7: 'Asia/Jakarta', 8: 'Asia/Makassar', 9: 'Asia/Jayapura'};
    final name = offset.inMinutes % 60 == 0 ? indonesia[offset.inHours] : null;
    if (name != null) return tz.getLocation(name);
    return tz.timeZoneDatabase.locations.values.firstWhere(
      (l) => l.currentTimeZone.offset == offset.inMilliseconds,
      orElse: () => tz.UTC,
    );
  }
}
