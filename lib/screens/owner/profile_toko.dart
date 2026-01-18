// lib/screens/owner/profile_toko.dart
//import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/store_profile_provider.dart';
//import '../../providers/admin_provider.dart';
import 'edit_profile_screen.dart';
import 'products/owner_products_screen.dart';
import 'stokbarang/stok_barang_screen.dart';
import 'performatoko/performa_toko_screen.dart';

class ProfileToko extends StatefulWidget {
  const ProfileToko({super.key});

  @override
  State<ProfileToko> createState() => _ProfileTokoState();
}

class _ProfileTokoState extends State<ProfileToko> {
  static const Color _bg = Color(0xFFF6F4FC);
  static const Color _primary = Color(0xFFD8C9FF);
  static const Color _text = Color(0xFF1F1F1F);

  //static const double _menuIconSize = 50;
  static const double _navIconSize = 30;

  bool _uploading = false;
  int _selectedBottomIndex = 0; // untuk highlight ungu pada bottom nav

  @override
  void initState() {
    super.initState();
    _initStore(); // ✅ DIPANGGIL DI SINI
  }

  Future<void> _initStore() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final userSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    // ⛔ kalau belum disetujui admin
    if (userSnap.data()?['ownerStatus'] != 'approved') {
      if (mounted) Navigator.pop(context);
      return;
    }

    final storeId = userSnap.data()?['ownerStoreId'];
    if (storeId == null) return;

    if (!mounted) return;

    await context.read<StoreProfileProvider>().loadFromFirestoreByStoreId(
      storeId,
    );
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Konfirmasi"),
          content: const Text("Apakah anda yakin ingin keluar dari akun ini?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Tidak"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("Ya"),
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}

    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  // --- Modal sesuai permintaan (disederhanakan) ---
  void _openProfileModal(StoreProfileProvider store) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.46,
          minChildSize: 0.32,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                children: [
                  // handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Header - avatar, name, small red (kembali ke user)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // avatar (non-tappable)
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: Colors.white,
                              backgroundImage: store.photoUrl.isNotEmpty
                                  ? NetworkImage(store.photoUrl)
                                  : null,
                              child: store.photoUrl.isEmpty
                                  ? const Icon(
                                      Icons.store,
                                      size: 36,
                                      color: Colors.black38,
                                    )
                                  : null,
                            ),

                            const SizedBox(width: 12),
                            // nama + email
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    store.name.isEmpty
                                        ? 'Nama Toko'
                                        : store.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    store.email.isEmpty
                                        ? 'email@toko.com'
                                        : store.email,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // SMALL RED: kembali menjadi user
                            // SMALL RED: kembali menjadi user
                            GestureDetector(
                              onTap: () async {
                                final yes = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Konfirmasi'),
                                    content: const Text(
                                      'Kembalikan akun ke mode user?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Tidak'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Ya'),
                                      ),
                                    ],
                                  ),
                                );

                                if (yes != true) return;

                                final uid =
                                    FirebaseAuth.instance.currentUser!.uid;

                                // 🔥 INI LOGIKA UTAMANYA
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(uid)
                                    .update({'activeMode': 'user'});

                                if (!mounted) return;

                                Navigator.pop(context); // tutup bottom sheet

                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  '/main', // home USER
                                  (route) => false,
                                );

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Berhasil kembali ke mode user',
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.person_remove,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'KEMBALI\nUSER',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // UBAH PROFILE button (mengganti OWNER TOKO)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const EditProfileScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFBFA7FF),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'UBAH PROFILE',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // (tombol lain dihapus sesuai permintaan)
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _onNavTap(int idx, VoidCallback navAction) {
    setState(() => _selectedBottomIndex = idx);
    navAction();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProfileProvider>();
    //final adminProv = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            if (_uploading) const LinearProgressIndicator(),

            Positioned(
              top: -120,
              right: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: _primary.withOpacity(.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: _primary.withOpacity(.6),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      /*IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.arrow_back, color: _text),
                        onPressed: () => Navigator.pop(context),
                      ), */
                      const SizedBox(width: 4),
                      const Text(
                        "Toko Saya",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _text,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/chat-litmart',
                          ); // pastikan route '/chat' ada
                        },
                        icon: const Icon(
                          Icons.chat_bubble_outline,
                          color: _text,
                          size: 24,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout, color: _text),
                        onPressed: _confirmLogout,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // tappable avatar -> buka modal
                          GestureDetector(
                            onTap: () => _openProfileModal(store),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 32,
                                  backgroundColor: Colors.white,
                                  backgroundImage: store.photoUrl.isNotEmpty
                                      ? NetworkImage(store.photoUrl)
                                      : null,
                                  child: store.photoUrl.isEmpty
                                      ? const Icon(
                                          Icons.store,
                                          size: 28,
                                          color: Colors.black38,
                                        )
                                      : null,
                                ),
                                // overlay edit icon (muncul untuk admin)
                                /*if (adminProv.isAdmin)
                                  Positioned(
                                    right: -6,
                                    bottom: -6,
                                    child: Material(
                                      elevation: 6,
                                      shape: const CircleBorder(),
                                      color: const Color(0xFFBFA7FF),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () {
                                          Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                                        },
                                        child: const Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: Icon(Icons.edit, size: 18, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),*/
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                store.name.isEmpty ? "Nama Toko" : store.name,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                store.email.isEmpty
                                    ? "email@toko.com"
                                    : store.email,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton(
                          onPressed: () {
                            if (store.id.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Store ID tidak ditemukan'),
                                ),
                              );
                              return;
                            }

                            Navigator.pushNamed(
                              context,
                              '/owner-kunjungi-toko',
                              arguments: {'storeId': store.id},
                            );
                          },

                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            side: const BorderSide(color: _text),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            "Kunjungi Toko",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        height: 1,
                        width: double.infinity,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 34),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _MenuIcon(
                            icon: Icons.inventory_2_outlined,
                            label: "Produk",
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const OwnerProductsScreen(),
                              ),
                            ),
                          ),
                          _MenuIcon(
                            icon: Icons.article_outlined,
                            label: "Stok Barang",
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StokBarangScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _MenuIcon(
                            icon: Icons.account_balance_wallet_outlined,
                            label: "Keuangan",
                            onTap: () =>
                                Navigator.pushNamed(context, '/owner-keuangan'),
                          ),
                          _MenuIcon(
                            icon: Icons.shopping_cart_outlined,
                            label: "Penjualan",
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/owner-penjualan',
                              arguments: {'storeId': store.id},
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _MenuIcon(
                          icon: Icons.show_chart,
                          label: "Performa Toko",
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PerformaTokoScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                  child: Container(
                    height: 65,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 10,
                          color: Colors.black12,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _navItem(
                          icon: Icons.inventory_2_outlined,
                          idx: 0,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const OwnerProductsScreen(),
                            ),
                          ),
                        ),
                        _navItem(
                          icon: Icons.article_outlined,
                          idx: 1,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StokBarangScreen(),
                            ),
                          ),
                        ),
                        _navItem(
                          icon: Icons.account_balance_wallet_outlined,
                          idx: 2,
                          onTap: () =>
                              Navigator.pushNamed(context, '/owner-keuangan'),
                        ),
                        _navItem(
                          icon: Icons.shopping_cart_outlined,
                          idx: 3,
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/owner-penjualan',
                            arguments: {'storeId': store.id},
                          ),
                        ),
                        _navItem(
                          icon: Icons.show_chart,
                          idx: 4,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PerformaTokoScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required int idx,
    required VoidCallback onTap,
  }) {
    final bool selected = _selectedBottomIndex == idx;
    return InkWell(
      onTap: () => _onNavTap(idx, onTap),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: selected ? _primary : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: _navIconSize,
          color: selected ? _text : Colors.black54,
        ),
      ),
    );
  }
}

class _MenuIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 110,
        child: Column(
          children: [
            Icon(icon, size: _MenuIconSize, color: Colors.black87),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _MenuTextColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // small constants to keep widget tidy
  static const double _MenuIconSize = 50;
  static const Color _MenuTextColor = Color(0xFF1F1F1F);
}
