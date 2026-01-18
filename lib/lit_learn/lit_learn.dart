import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import 'detail_learn_screen.dart';
import 'add_article_screen.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart'; 


class LitLearnScreen extends StatefulWidget {
  const LitLearnScreen({super.key});

  @override
  State<LitLearnScreen> createState() => _LitLearnScreenState();
}

class _LitLearnScreenState extends State<LitLearnScreen> {
  final _searchC = TextEditingController();
  String _q = '';
  /*bool isAdmin = false;
  //int _selectedIndex = 0; // ⬅️ DIPAKAI UNTUK NAV

  @override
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

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  Query<Map<String, dynamic>> _baseQuery() {
    return FirebaseFirestore.instance
        .collection('articles')
        .where('published', isEqualTo: true);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AdminProvider>().isAdmin;
    //final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),

      // ================= APPBAR =================
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F4FC),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Lit-Learn',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
            fontSize: 20,
            fontFamily: 'Poppins',
          ),
        ),
      ),

      body: SafeArea(
        bottom: true,
        child: Column(
          children: [
            // ===== BANNER ADMIN =====
            if (isAdmin)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.shield, size: 18, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Anda sedang melihat sebagai Admin',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ===== SEARCH =====
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: TextField(
                  controller: _searchC,
                  onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'Search artikel atau brand',
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            // ===== LIST =====
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _baseQuery().snapshots(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snap.data!.docs.where((d) {
                    if (_q.isEmpty) return true;
                    final data = d.data();
                    final title = (data['title'] ?? '')
                        .toString()
                        .toLowerCase();
                    final brand = (data['brandName'] ?? '')
                        .toString()
                        .toLowerCase();
                    return title.contains(_q) || brand.contains(_q);
                  }).toList();

                  if (docs.isEmpty) {
                    return const Center(child: Text('Belum ada artikel'));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, i) {
                      final a = docs[i].data();
                      return _ArticleCard(
                        brand: a['brandName'] ?? '',
                        title: a['title'] ?? '',
                        thumbUrl: a['thumbUrl'] ?? '',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailLearnScreen(articleId: docs[i].id),
                            ),
                          );
                        },
                        onDelete: isAdmin
                            ? () async {
                                await FirebaseFirestore.instance
                                    .collection('articles')
                                    .doc(docs[i].id)
                                    .delete();
                              }
                            : null,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // ================= BODY =================
      /*body: Column(
        children: [
          // ===== BANNER ADMIN =====
          if (isAdmin)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: const [
                  Icon(Icons.shield, size: 18, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Anda sedang melihat sebagai Admin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ===== SEARCH (USER & ADMIN) =====
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: TextField(
                controller: _searchC,
                onChanged: (v) =>
                    setState(() => _q = v.trim().toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Search artikel atau brand',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // ===== LIST ARTIKEL =====
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _baseQuery().snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snap.data!.docs.where((d) {
                  if (_q.isEmpty) return true;
                  final data = d.data();
                  final title =
                      (data['title'] ?? '').toString().toLowerCase();
                  final brand =
                      (data['brandName'] ?? '').toString().toLowerCase();
                  return title.contains(_q) || brand.contains(_q);
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('Belum ada artikel'));
                }

                return ListView.separated(
                  padding:
                      EdgeInsets.fromLTRB(16, 10, 16, 100 + bottomInset),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final a = docs[i].data();

                    return _ArticleCard(
                      brand: a['brandName'] ?? '',
                      title: a['title'] ?? '',
                      thumbUrl: a['thumbUrl'] ?? '',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DetailLearnScreen(articleId: docs[i].id),
                          ),
                        );
                      },
                      onDelete: isAdmin
                          ? () async {
                              await FirebaseFirestore.instance
                                  .collection('articles')
                                  .doc(docs[i].id)
                                  .delete();
                            }
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),*/

      // ===== FAB ADMIN =====
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFD0B3F3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddArticleScreen()),
                );
              },
              child: const Icon(Icons.add, color: Colors.black),
            )
          : null,

      // ================= NAV BAWAH =================
    );
  }

  // ================= NAV BUTTON =================
}

// ================= ARTICLE CARD =================
class _ArticleCard extends StatelessWidget {
  final String brand;
  final String title;
  final String thumbUrl;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _ArticleCard({
    required this.brand,
    required this.title,
    required this.thumbUrl,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE6E5EB),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(radius: 8),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      if (onDelete != null)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 18,
                          ),
                          onPressed: onDelete,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 90,
                height: 90,
                color: Colors.grey.shade400,
                child: thumbUrl.isEmpty
                    ? null
                    : Image.network(thumbUrl, fit: BoxFit.cover),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
