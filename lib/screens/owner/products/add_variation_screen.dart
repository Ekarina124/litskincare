// lib/screens/owner/products/add_variation_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/product_provider.dart';
import '../../../models/variation_model.dart';
import '../../../models/variation_option_model.dart';

class AddVariationScreen extends StatefulWidget {
  const AddVariationScreen({super.key});

  @override
  State<AddVariationScreen> createState() => _AddVariationScreenState();
}

class _AddVariationScreenState extends State<AddVariationScreen> {
  final TextEditingController _varNameC = TextEditingController();
  final TextEditingController _optionC = TextEditingController();

  List<String> options = [];

  static const Color lilac = Color(0xFFF4EDFF);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      if (provider.variations.isNotEmpty) {
        final v = provider.variations.first;
        _varNameC.text = v.name ?? '';
        options = v.options.map((opt) => opt.name).toList();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _varNameC.dispose();
    _optionC.dispose();
    super.dispose();
  }

  void _addOption() {
    final text = _optionC.text.trim();
    if (text.isEmpty) return;
    setState(() {
      options.add(text);
    });
    _optionC.clear();
  }

  void _removeOption(String opt) {
    setState(() {
      options.remove(opt);
    });
  }

  void _save() {
    if (_varNameC.text.trim().isEmpty || options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Isi nama variasi & minimal 1 opsi.")));
      return;
    }

    final provider = context.read<ProductProvider>();

    String id;
    if (provider.variations.isNotEmpty) {
      id = provider.variations.first.id;
      provider.removeVariationById(id);
    } else {
      id = DateTime.now().millisecondsSinceEpoch.toString();
    }

    final optionModels = options.asMap().entries.map((entry) {
      final idx = entry.key;
      final text = entry.value;
      return VariationOptionModel(id: '${id}_$idx', name: text);
    }).toList();

    final newVariation = VariationModel(id: id, name: _varNameC.text.trim(), options: optionModels);

    provider.addVariation(newVariation);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lilac,
      appBar: AppBar(
        backgroundColor: lilac,
        elevation: 0,
        title: const Text("Variasi Produk", style: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.w700, fontSize: 16, color: Colors.black87)),
        centerTitle: true,
        actions: [TextButton(onPressed: _save, child: const Text("Simpan", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black)))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Nama Variasi", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Container(height: 45, padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
              child: TextField(controller: _varNameC, decoration: const InputDecoration(border: InputBorder.none, hintText: "Contoh: Shade, Warna, Ukuran..."))),
          const SizedBox(height: 24),
          const Text("Opsi Variasi", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: Container(height: 45, padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                child: TextField(controller: _optionC, decoration: const InputDecoration(border: InputBorder.none, hintText: "Masukkan opsi (ex: Vanilla, Beige...)")))),
            const SizedBox(width: 10),
            InkWell(onTap: _addOption, borderRadius: BorderRadius.circular(50), child: Container(width: 45, height: 45, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.add, size: 26))),
          ]),
          const SizedBox(height: 16),
          ...options.map((opt) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(opt, style: const TextStyle(fontWeight: FontWeight.w600)), InkWell(onTap: () => _removeOption(opt), child: const Icon(Icons.close, size: 20))]))).toList(),
        ]),
      ),
    );
  }
}