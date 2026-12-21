import 'package:url_launcher/url_launcher.dart';

import '../data/models/customer.dart';
import '../data/models/debt.dart';
import '../data/models/payment.dart';
import '../utils/formatters.dart';
import 'debt_calculator.dart';

/// Pengingat utang lewat WhatsApp: membuka chat pelanggan dengan pesan terisi.
/// Pesan dikirim oleh pemilik warung sendiri (tanpa API atau server).
class WhatsAppService {
  /// 0812... atau +62 812... menjadi 62812...; null jika tidak valid.
  static String? number(String phone) {
    var d = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('0')) d = '62${d.substring(1)}';
    if (!d.startsWith('62') || d.length < 10 || d.length > 15) return null;
    return d;
  }

  /// Rincian utang yang belum lunas beserta totalnya.
  static String message({
    required Customer customer,
    required List<Debt> debts,
    required List<Payment> payments,
    required DebtCalculator calc,
    DateTime? now,
  }) {
    final open = debts.where((d) => calc.remaining(d, payments) > 0).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final lines = [
      for (final d in open)
        '- ${rupiah(calc.remaining(d, payments))}, jatuh tempo ${tanggal(d.dueDate)}'
            '${calc.status(d, payments, now: now) == DebtStatus.jatuhTempo ? ' (sudah lewat)' : ''}'
    ];
    final total = open.fold(0, (s, d) => s + calc.remaining(d, payments));
    return 'Halo ${customer.name}, ini pengingat utang di warung.\n'
        '${lines.join('\n')}\n'
        'Total: ${rupiah(total)}\n'
        'Mohon dilunasi sesuai jatuh tempo. Terima kasih.';
  }

  /// true jika WhatsApp berhasil dibuka.
  static Future<bool> open(String phone, String text) async {
    final n = number(phone);
    if (n == null) return false;
    final uri = Uri.parse('https://wa.me/$n?text=${Uri.encodeComponent(text)}');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
