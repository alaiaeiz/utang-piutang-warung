import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/customer.dart';
import 'customer_controller.dart';

const _green = Color(0xFF21745B), _ink = Color(0xFF26332D), _muted = Color(0xFF858A84);
const _background = Color(0xFFFAF7F2), _border = Color(0xFFE8E3DA);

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
  void dispose() { _name.dispose(); _phone.dispose(); _address.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await _controller.save(existing: _existing, name: _name.text, phone: _phone.text, address: _address.text);
    if (ok) {
      Get.back();
      Get.snackbar('Berhasil', 'Data pelanggan disimpan.', snackPosition: SnackPosition.TOP);
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label, prefixIcon: Icon(icon, color: _muted, size: 20), filled: true, fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _green, width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.redAccent)),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
  );

  @override
  Widget build(BuildContext context) {
    final isEdit = _existing != null;
    return Scaffold(backgroundColor: _background,
      appBar: AppBar(backgroundColor: _background, foregroundColor: _ink, elevation: 0,
        title: Text(isEdit ? 'Edit Pelanggan' : 'Tambah Pelanggan', style: const TextStyle(fontWeight: FontWeight.w700))),
      body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
        Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: const Color(0xFFE5F0E9), borderRadius: BorderRadius.circular(16)),
          child: Row(children: [const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person_add_alt_1, color: _green)),
            const SizedBox(width: 12), Expanded(child: Text(isEdit ? 'Perbarui informasi pelanggan agar catatan tetap akurat.' : 'Masukkan informasi pelanggan yang ingin dicatat di warung.',
              style: const TextStyle(color: _ink, fontSize: 13, height: 1.4)))])),
        const SizedBox(height: 25),
        const Text('Informasi Pelanggan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
        const SizedBox(height: 16),
        TextFormField(controller: _name, textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next,
          decoration: _decoration('Nama lengkap *', Icons.person_outline),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi.' : null),
        const SizedBox(height: 16),
        TextFormField(controller: _phone, keyboardType: TextInputType.phone, textInputAction: TextInputAction.next,
          decoration: _decoration('Nomor HP', Icons.phone_outlined), validator: (v) {
            final t = v?.trim() ?? ''; if (t.isEmpty) return null;
            return RegExp(r'^\+?[0-9]{8,15}$').hasMatch(t) ? null : 'Nomor HP tidak valid (8-15 angka).';
          }),
        const SizedBox(height: 16),
        TextFormField(controller: _address, textCapitalization: TextCapitalization.sentences, maxLines: 3, minLines: 2,
          decoration: _decoration('Alamat', Icons.location_on_outlined).copyWith(alignLabelWithHint: true)),
      ])),
      bottomNavigationBar: SafeArea(minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Obx(() => SizedBox(height: 54, child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white,
            disabledBackgroundColor: _green.withValues(alpha: 0.55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          onPressed: _controller.isSaving.value ? null : _submit,
          child: _controller.isSaving.value ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(isEdit ? 'Simpan Perubahan' : 'Simpan'),
        )))),
    );
  }
}
