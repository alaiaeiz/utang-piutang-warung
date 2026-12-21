import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/customer.dart';
import '../../data/models/debt.dart';
import '../../routes/app_routes.dart';
import '../../services/debt_calculator.dart';
import '../../services/whatsapp_service.dart';
import '../../utils/formatters.dart';
import '../debts/debt_controller.dart';
import 'customer_controller.dart';

const _green = Color(0xFF21745B), _ink = Color(0xFF26332D), _muted = Color(0xFF858A84);
const _background = Color(0xFFFAF7F2), _border = Color(0xFFE8E3DA);

class CustomerDetailView extends StatelessWidget {
  const CustomerDetailView({super.key});

  Future<void> _confirmDeleteDebt(Debt d) async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: const Text('Hapus utang?'), content: Text('Utang ${rupiah(d.amount)} akan dihapus.'),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: const Text('Batal')),
        TextButton(onPressed: () => Get.back(result: true), child: const Text('Hapus')),
      ],
    ));
    if (ok == true) await Get.find<DebtController>().deleteDebt(d);
  }

  Widget _debtActions(Debt d, DebtStatus status, bool hasPayments) {
    return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      IconButton(
        tooltip: 'Catat cicilan',
        onPressed: status == DebtStatus.lunas
            ? null
            : () => Get.toNamed(AppRoutes.PAYMENT_FORM, arguments: d),
        icon: const Icon(Icons.payments_outlined, color: _green),
      ),
      IconButton(
        tooltip: 'Riwayat cicilan',
        onPressed: () => Get.toNamed(AppRoutes.PAYMENT_LIST, arguments: d),
        icon: const Icon(Icons.history, color: _green),
      ),
      IconButton(
        tooltip: 'Edit utang',
        onPressed: () => Get.toNamed(AppRoutes.DEBT_FORM, arguments: d),
        icon: const Icon(Icons.edit_outlined, color: _green),
      ),
      IconButton(
        tooltip: hasPayments
            ? 'Utang yang sudah memiliki cicilan tidak dapat dihapus'
            : 'Hapus utang',
        onPressed: hasPayments ? null : () => _confirmDeleteDebt(d),
        icon: const Icon(Icons.delete_outline, color: Colors.red),
      ),
    ]);
  }

  Future<void> _remind(Customer x) async {
    final ctrl = Get.find<DebtController>();
    String? err;
    if (WhatsAppService.number(x.phone) == null) {
      err = 'Isi nomor HP pelanggan dengan benar (08... atau +62...).';
    } else if (ctrl.totalRemainingOf(x.id) == 0) {
      err = 'Tidak ada utang yang belum lunas.';
    } else if (!await WhatsAppService.open(
        x.phone,
        WhatsAppService.message(
          customer: x,
          debts: ctrl.debtsOf(x.id),
          payments: ctrl.payments,
          calc: Get.find<DebtCalculator>(),
        ))) {
      err = 'WhatsApp tidak bisa dibuka.';
    }
    if (err != null) {
      Get.snackbar('WhatsApp', err, snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerCtrl = Get.find<CustomerController>();
    final debtCtrl = Get.find<DebtController>();
    final String id = (Get.arguments as Customer).id;
    return Obx(() {
      final customer = customerCtrl.customers.firstWhereOrNull((c) => c.id == id);
      if (customer == null) return Scaffold(backgroundColor: _background, appBar: AppBar(backgroundColor: _background),
        body: const Center(child: Text('Pelanggan tidak ditemukan.')));
      final debts = debtCtrl.debtsOf(id);
      return Scaffold(
        backgroundColor: _background,
        appBar: AppBar(backgroundColor: _background, foregroundColor: _ink, elevation: 0,
          title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          actions: [IconButton(icon: const Icon(Icons.send_outlined, color: _green),
            tooltip: 'Kirim pengingat WhatsApp', onPressed: () => _remind(customer)),
            TextButton(onPressed: () => Get.toNamed(AppRoutes.CUSTOMER_FORM, arguments: customer),
            child: const Text('Edit', style: TextStyle(color: _green, fontWeight: FontWeight.w700))), const SizedBox(width: 8)]),
        floatingActionButton: FloatingActionButton.extended(backgroundColor: _green, foregroundColor: Colors.white,
          onPressed: () => Get.toNamed(AppRoutes.DEBT_FORM, arguments: id), icon: const Icon(Icons.add),
          label: const Text('Catat Utang', style: TextStyle(fontWeight: FontWeight.w600))),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: _border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total sisa utang', style: TextStyle(color: _muted, fontSize: 13)), const SizedBox(height: 4),
              Text(rupiah(debtCtrl.totalRemainingOf(id)), style: const TextStyle(color: _ink, fontSize: 29, fontWeight: FontWeight.w800, height: 1.15)),
              if (customer.phone.isNotEmpty) ...[const SizedBox(height: 8), Row(children: [const Icon(Icons.phone_outlined, size: 16, color: _muted), const SizedBox(width: 6), Text(customer.phone, style: const TextStyle(color: _muted))])],
              if (customer.address.isNotEmpty) ...[const SizedBox(height: 5), Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.location_on_outlined, size: 16, color: _muted), const SizedBox(width: 6), Expanded(child: Text(customer.address, style: const TextStyle(color: _muted)))])],
            ])),
          const SizedBox(height: 24),
          Row(children: [const Expanded(child: Text('Daftar Utang', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _ink))),
            Text('${debts.length} transaksi', style: const TextStyle(fontSize: 12, color: _muted))]),
          const SizedBox(height: 12),
          if (debts.isEmpty) Container(padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: _border)),
            child: const Column(children: [Icon(Icons.receipt_long_outlined, size: 34, color: _muted), SizedBox(height: 10),
              Text('Belum ada utang', style: TextStyle(fontWeight: FontWeight.w700, color: _ink)), SizedBox(height: 4),
              Text('Catatan utang pelanggan akan muncul di sini.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 13))]))
          else ...debts.map((d) {
            final status = debtCtrl.statusOf(d);
            return Padding(padding: const EdgeInsets.only(bottom: 12), child: Material(color: Colors.white, borderRadius: BorderRadius.circular(18),
              child: Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: _border)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(rupiah(debtCtrl.remainingOf(d)),
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: _ink))), _StatusChip(status)]),
                    const SizedBox(height: 8),
                    Text('Sisa utang · Awal ${rupiah(d.amount)} · Dibayar ${rupiah(debtCtrl.paidOf(d))}', style: const TextStyle(fontSize: 12, color: _muted)),
                    const SizedBox(height: 4), Row(children: [const Icon(Icons.event_outlined, size: 14, color: _muted), const SizedBox(width: 5),
                      Text('Jatuh tempo ${tanggal(d.dueDate)}', style: const TextStyle(fontSize: 12, color: _muted))]),
                    if (d.description.isNotEmpty) ...[const SizedBox(height: 8), Text(d.description, style: const TextStyle(fontSize: 13, color: _ink))],
                    const SizedBox(height: 4),
                    _debtActions(d, status, debtCtrl.paidOf(d) > 0),
                  ]))));
          }),
        ]),
      );
    });
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final DebtStatus status;
  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (status) {
      DebtStatus.lunas => ('Lunas', const Color(0xFFE2F1E8), const Color(0xFF28734F)),
      DebtStatus.belumLunas => ('Belum Lunas', const Color(0xFFFFF0D5), const Color(0xFF94651C)),
      DebtStatus.jatuhTempo => ('Jatuh Tempo', const Color(0xFFFBE5E3), const Color(0xFFAD4540)),
    };
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: foreground, fontSize: 11, fontWeight: FontWeight.w700)));
  }
}
