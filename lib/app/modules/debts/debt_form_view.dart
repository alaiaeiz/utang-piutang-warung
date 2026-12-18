import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../data/models/debt.dart';
import '../../utils/formatters.dart';
import 'debt_controller.dart';

class DebtFormView extends StatefulWidget {
  const DebtFormView({super.key});

  @override
  State<DebtFormView> createState() => _DebtFormViewState();
}

class _DebtFormViewState extends State<DebtFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<DebtController>();
  // Arguments: String (id pelanggan) untuk utang baru, Debt untuk edit.
  final dynamic _args = Get.arguments;
  late final Debt? _existing = _args is Debt ? _args : null;
  late final String _customerId = _existing?.customerId ?? _args as String;
  final _amount = TextEditingController();
  final _description = TextEditingController();
  final _transactionText = TextEditingController();
  final _dueText = TextEditingController();
  DateTime _transaction = DateTime.now();
  DateTime? _due;

  @override
  void initState() {
    super.initState();
    final e = _existing;
    if (e != null) {
      _transaction = e.transactionDate;
      _due = e.dueDate;
      _amount.text = e.amount.toString();
      _description.text = e.description;
      _dueText.text = tanggal(e.dueDate);
    }
    _transactionText.text = tanggal(_transaction);
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _transactionText.dispose();
    _dueText.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDue}) async {
    final initial = isDue ? (_due ?? _transaction) : _transaction;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isDue) {
        _due = picked;
        _dueText.text = tanggal(picked);
      } else {
        _transaction = picked;
        _transactionText.text = tanggal(picked);
      }
    });
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final e = _existing;
    final amount = int.parse(_amount.text);
    final ok = e == null
        ? await _controller.addDebt(
            customerId: _customerId,
            amount: amount,
            description: _description.text,
            transactionDate: _transaction,
            dueDate: _due!,
          )
        : await _controller.updateDebt(
            existing: e,
            amount: amount,
            description: _description.text,
            transactionDate: _transaction,
            dueDate: _due!,
          );
    if (ok) {
      Get.back();
      Get.snackbar('Berhasil', e == null ? 'Utang dicatat.' : 'Utang diubah.',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_existing == null ? 'Catat Utang' : 'Edit Utang')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Nominal (Rp) *',
                    border: OutlineInputBorder()),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) {
                    return 'Nominal harus berupa angka lebih dari 0.';
                  }
                  final e = _existing;
                  if (e != null && n < _controller.paidOf(e)) {
                    return 'Tidak boleh di bawah yang sudah dibayar (${rupiah(_controller.paidOf(e))}).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(
                    labelText: 'Keterangan', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _transactionText,
                readOnly: true,
                onTap: () => _pickDate(isDue: false),
                decoration: const InputDecoration(
                    labelText: 'Tanggal transaksi',
                    suffixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dueText,
                readOnly: true,
                onTap: () => _pickDate(isDue: true),
                decoration: const InputDecoration(
                    labelText: 'Jatuh tempo *',
                    suffixIcon: Icon(Icons.event),
                    border: OutlineInputBorder()),
                validator: (_) {
                  if (_due == null) return 'Pilih tanggal jatuh tempo.';
                  if (_dateOnly(_due!).isBefore(_dateOnly(_transaction))) {
                    return 'Jatuh tempo tidak boleh sebelum tanggal transaksi.';
                  }
                  return null;
                },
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
