import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddArticleScreen extends StatefulWidget {
  const AddArticleScreen({super.key});

  @override
  State<AddArticleScreen> createState() => _AddArticleScreenState();
}

class _AddArticleScreenState extends State<AddArticleScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleC = TextEditingController();
  final _brandC = TextEditingController();
  final _thumbC = TextEditingController();
  final _coverC = TextEditingController();
  final _excerptC = TextEditingController();
  final _contentC = TextEditingController();

  bool _published = true;
  bool _saving = false;

  @override
  void dispose() {
    _titleC.dispose();
    _brandC.dispose();
    _thumbC.dispose();
    _coverC.dispose();
    _excerptC.dispose();
    _contentC.dispose();
    super.dispose();
  }

  // 🟣 Simpan artikel ke Firestore
  Future<void> _saveArticle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await FirebaseFirestore.instance.collection('articles').add({
        'title': _titleC.text.trim(),
        'brandName': _brandC.text.trim(),
        'thumbUrl': _thumbC.text.trim(),
        'coverUrl': _coverC.text.trim(),
        'excerpt': _excerptC.text.trim(),
        'content': _contentC.text.trim(),
        'published': _published,
        'publishedAt': FieldValue.serverTimestamp(),
        'stats': {
          'views': 0,
          'likes': 0,
          'shares': 0,
          'comments': 0,
        },
      });

      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Artikel berhasil disimpan!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan artikel: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F4FC),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Tambah Artikel',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _saveArticle,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text(
                    'Simpan',
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // === BODY ===
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildTextField(
                controller: _titleC,
                label: 'Judul *',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _brandC,
                label: 'Brand / Penulis *',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Brand wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _thumbC,
                label: 'Thumb URL (opsional)',
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _coverC,
                label: 'Cover URL (opsional)',
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _excerptC,
                label: 'Excerpt (opsional)',
                maxLines: 2,
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _contentC,
                label: 'Konten *',
                maxLines: 8,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Konten wajib diisi' : null,
              ),
              const SizedBox(height: 12),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Published'),
                value: _published,
                onChanged: (v) => setState(() => _published = v),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _saving ? null : _saveArticle,
                icon: const Icon(Icons.check),
                label: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Simpan Artikel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD0B3F3),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==== REUSABLE FIELD ====
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: Colors.black87),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFD0B3F3), width: 2),
        ),
      ),
    );
  }
}
