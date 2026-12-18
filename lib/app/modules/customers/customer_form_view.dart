import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/customer.dart';
import 'customer_controller.dart';

class CustomerFormView extends StatefulWidget {
  const CustomerFormView({super.key});

  @override
  State<CustomerFormView> createState() => _CustomerFormViewState();
}

class _CustomerFormViewState extends State<CustomerFormView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<CustomerController>();
  late final Customer? _existing = Get.arguments as Customer?;
  late final _name = TextEditingController(text: _existing?.name ?? '');
  late final _phone = TextEditingController(text: _existing?.phone ?? '');
  late final _address = TextEditingController(text: _existing?.address ?? '');

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await _controller.save(
      existing: _existing,
      name: _name.text,
      phone: _phone.text,
      address: _address.text,
    );
    if (ok) {
      Get.back();
      Get.snackbar('Berhasil', 'Data pelanggan disimpan.',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_existing == null ? 'Tambah Pelanggan' : 'Edit Pelanggan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                    labelText: 'Nama *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Nomor HP', border: OutlineInputBorder()),
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return null;
                  return RegExp(r'^\+?[0-9]{8,15}$').hasMatch(t)
                      ? null
                      : 'Nomor HP tidak valid (8-15 angka).';
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _address,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: 'Alamat', border: OutlineInputBorder()),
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
