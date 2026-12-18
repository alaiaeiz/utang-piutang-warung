import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../data/models/debt.dart';
import '../../data/models/payment.dart';
import '../../utils/formatters.dart';
import '../debts/debt_controller.dart';
import 'payment_controller.dart';

class PaymentFormView extends StatefulWidget {
  const PaymentFormView({super.key});

  @override
  State<PaymentFormView> createState() => _PaymentFormViewState();
}

class _PaymentFormViewState extends State<PaymentFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<PaymentController>();
  final _debtCtrl = Get.find<DebtController>();
  // Arguments: Debt untuk cicilan baru, Payment untuk edit.
  final dynamic _args = Get.arguments;
  late final Payment? _existing = _args is Payment ? _args : null;
  late final Debt _debt = () {
    final e = _existing;
    return e == null
        ? _args as Debt
        : _debtCtrl.debts.firstWhere((d) => d.id == e.debtId);
  }();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _dateText = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final e = _existing;
    if (e != null) {
      _date = e.paymentDate;
      _amount.text = e.amount.toString();
      _note.text = e.note;
    }
    _dateText.text = tanggal(_date);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _dateText.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _date.isBefore(_debt.transactionDate) ? _debt.transactionDate : _date,
      firstDate: _debt.transactionDate,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateText.text = tanggal(picked);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final e = _existing;
    final amount = int.parse(_amount.text);
    final ok = e == null
        ? await _controller.addPayment(
            debt: _debt, amount: amount, date: _date, note: _note.text)
        : await _controller.updatePayment(
            existing: e,
            debt: _debt,
            amount: amount,
            date: _date,
            note: _note.text);
    if (ok) {
      Get.back();
      Get.snackbar(
          'Berhasil', e == null ? 'Cicilan dicatat.' : 'Cicilan diubah.',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Saat edit, nominal cicilan lama dikembalikan dulu ke sisa utang.
    final available =
        _debtCtrl.remainingOf(_debt) + (_existing?.amount ?? 0);
    return Scaffold(
      appBar: AppBar(
          title: Text(_existing == null ? 'Catat Cicilan' : 'Edit Cicilan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: ListTile(
                  title: Text(
                      _existing == null ? 'Sisa utang' : 'Maksimal cicilan'),
                  subtitle: Text(
                      'Total ${rupiah(_debt.amount)} · Jatuh tempo ${tanggal(_debt.dueDate)}'),
                  trailing: Text(rupiah(available),
                      style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Nominal bayar (Rp) *',
                  border: const OutlineInputBorder(),
                  suffix: TextButton(
                    onPressed: () => _amount.text = available.toString(),
                    child: const Text('Lunasi'),
                  ),
                ),
                validator: (v) => _controller
                    .validate(int.tryParse(v ?? ''), _debt, editing: _existing),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dateText,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                    labelText: 'Tanggal bayar',
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(
                    labelText: 'Catatan', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: Obx(() => FilledButton(
                      onPressed: _controller.isSaving.value ? null : _submit,
                      child: _controller.isSaving.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Simpan'),
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
