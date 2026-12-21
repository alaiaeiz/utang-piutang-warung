import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../services/notification_service.dart';

class NotificationHistoryView extends StatefulWidget {
  const NotificationHistoryView({super.key});

  @override
  State<NotificationHistoryView> createState() =>
      _NotificationHistoryViewState();
}

class _NotificationHistoryViewState extends State<NotificationHistoryView> {
  final _notif = Get.find<NotificationService>();
  late Future<List<Map<String, Object?>>> _items = _notif.history();

  Future<void> _clear() async {
    await _notif.clearHistory();
    setState(() => _items = _notif.history());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Riwayat Notifikasi'), actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus riwayat',
            onPressed: _clear,
          ),
        ]),
        body: FutureBuilder<List<Map<String, Object?>>>(
          future: _items,
          builder: (_, s) {
            if (s.hasError) {
              return const Center(child: Text('Gagal memuat riwayat.'));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = s.data!;
            if (list.isEmpty) {
              return const Center(child: Text('Belum ada notifikasi.'));
            }
            return ListView.separated(
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final n = list[i];
                final at = DateTime.parse(n['created_at'] as String);
                return ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(n['title'] as String),
                  subtitle: Text(n['body'] as String),
                  trailing: Text(DateFormat('dd/MM HH:mm').format(at),
                      style: const TextStyle(fontSize: 12)),
                );
              },
            );
          },
        ),
      );
}
