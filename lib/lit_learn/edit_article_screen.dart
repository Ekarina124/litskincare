import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditArticleScreen extends StatefulWidget {
  final String articleId;
  const EditArticleScreen({super.key, required this.articleId});

  @override
  State<EditArticleScreen> createState() => _EditArticleScreenState();
}

class _EditArticleScreenState extends State<EditArticleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _brandC = TextEditingController();
  final _thumbC = TextEditingController();
  final _coverC = TextEditingController();
  final _excerptC = TextEditingController();
  final _contentC = TextEditingController();
  bool _published = true;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadArticle();
  }

  Future<void> _loadArticle() async {
    final doc = await FirebaseFirestore.instance
        .collection('articles')
        .doc(widget.articleId)
        .get();
    if (doc.exists) {
      final a = doc.data()!;
      _titleC.text = a['title'] ?? '';
      _brandC.text = a['brandName'] ?? '';
      _thumbC.text = a['thumbUrl'] ?? '';
      _coverC.text = a['coverUrl'] ?? '';
      _excerptC.text = a['excerpt'] ?? '';
      _contentC.text = a['content'] ?? '';
      _published = a['published'] ?? true;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _updateArticle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance
          .collection('articles')
          .doc(widget.articleId)
          .update({
        'title': _titleC.text.trim(),
        'brandName': _brandC.text.trim(),
        'thumbUrl': _thumbC.text.trim(),
        'coverUrl': _coverC.text.trim(),
        'excerpt': _excerptC.text.trim(),
        'content': _contentC.text.trim(),
        'published': _published,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Artikel berhasil diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),
      appBar: AppBar(
        title: const Text('Edit Artikel'),
        backgroundColor: const Color(0xFFD0B3F3),
        actions: [
          TextButton(
            onPressed: _saving ? null : _updateArticle,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Simpan', style: TextStyle(color: Colors.black)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleC,
                decoration: const InputDecoration(labelText: 'Judul *'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Judul wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _brandC,
                decoration:
                    const InputDecoration(labelText: 'Brand / Penulis *'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Brand wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _thumbC,
                decoration:
                    const InputDecoration(labelText: 'Thumb URL (opsional)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _coverC,
                decoration:
                    const InputDecoration(labelText: 'Cover URL (opsional)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _excerptC,
                decoration:
                    const InputDecoration(labelText: 'Excerpt (opsional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentC,
                decoration:
                    const InputDecoration(labelText: 'Konten *'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Konten wajib diisi'
                    : null,
                maxLines: 8,
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Published'),
                value: _published,
                onChanged: (v) => setState(() => _published = v),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saving ? null : _updateArticle,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
