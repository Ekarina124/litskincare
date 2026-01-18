import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import 'edit_article_screen.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';


class DetailLearnScreen extends StatefulWidget {
  final String articleId;
  const DetailLearnScreen({super.key, required this.articleId});

  @override
  State<DetailLearnScreen> createState() => _DetailLearnScreenState();
}

class _DetailLearnScreenState extends State<DetailLearnScreen> {
  //bool isAdmin = false;
  bool _showAdminActions = false;

  /*@override
  void initState() {
    super.initState();
    _checkAdminRole();
  }

  Future<void> _checkAdminRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (snap.exists && snap.data()?['role'] == 'admin') {
        setState(() => isAdmin = true);
      }
    }
  }*/

  Future<void> _deleteArticle() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Artikel'),
        content: const Text('Apakah Anda yakin ingin menghapus artikel ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('articles')
          .doc(widget.articleId)
          .delete();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Artikel berhasil dihapus')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AdminProvider>().isAdmin;

    final docRef = FirebaseFirestore.instance
        .collection('articles')
        .doc(widget.articleId);

    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: docRef.get(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snap.data!.exists) {
          return const Scaffold(
            body: Center(child: Text('Artikel tidak ditemukan')),
          );
        }

        final a = snap.data!.data()!;
        docRef
            .update({'stats.views': FieldValue.increment(1)})
            .catchError((_) {});

        final title = a['title'] ?? '';
        final brand = a['brandName'] ?? '';
        final cover = a['coverUrl'] ?? '';
        final excerpt = a['excerpt'] ?? '';
        final content = a['content'] ?? '';

        return Scaffold(
          backgroundColor: const Color(0xFFF6F4FC),

          // ================= APPBAR =================
          appBar: AppBar(
            backgroundColor: const Color(0xFFF6F4FC),
            elevation: 0,
            leading: const BackButton(color: Colors.black),
            centerTitle: true,
            title: const Text(
              'Lit-Learn',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          // ================= BODY =================
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const CircleAvatar(radius: 12),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            brand,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: cover.isEmpty
                            ? Container(color: Colors.grey.shade300)
                            : Image.network(
                                cover,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (excerpt.isNotEmpty)
                      Text(
                        excerpt,
                        style:
                            const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      content.isEmpty
                          ? 'Konten belum tersedia.'
                          : content,
                      style:
                          const TextStyle(fontSize: 15, height: 1.6),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),

              // ================= ADMIN ACTIONS =================
              if (isAdmin) ...[
                Positioned(
                  bottom: 140,
                  right: 20,
                  child: AnimatedOpacity(
                    opacity: _showAdminActions ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: FloatingActionButton.extended(
                      heroTag: 'delete',
                      backgroundColor: Colors.redAccent,
                      icon: const Icon(Icons.delete),
                      label: const Text('HAPUS'),
                      onPressed: _deleteArticle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 80,
                  right: 20,
                  child: AnimatedOpacity(
                    opacity: _showAdminActions ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: FloatingActionButton.extended(
                      heroTag: 'edit',
                      backgroundColor: const Color(0xFFD0B3F3),
                      icon: const Icon(Icons.edit),
                      label: const Text('EDIT'),
                      onPressed: () async {
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditArticleScreen(
                              articleId: widget.articleId,
                            ),
                          ),
                        );
                        if (updated == true) setState(() {});
                      },
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: FloatingActionButton(
                    heroTag: 'main',
                    backgroundColor: const Color(0xFF9B6EF3),
                    child: Icon(
                      _showAdminActions
                          ? Icons.close
                          : Icons.edit,
                    ),
                    onPressed: () {
                      setState(() {
                        _showAdminActions = !_showAdminActions;
                      });
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
