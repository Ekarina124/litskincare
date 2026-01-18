import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';


// >>>> PENTING: import home dokter
import '../doctor/home_dokter_screen.dart';
import 'profile_edit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool loading = true;
  String? userRole;

  // ==============================
  // 🔥 NAV INDEX ADA DI SINI
  // ==============================

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // ============================================================
  // AMBIL DATA USER
  // ============================================================
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() => loading = false);
      return;
    }

    try {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);
      final docSnap = await docRef.get();
      final data = docSnap.data()!;
      final role = data['role'] ?? 'user';
      final ownerStatus = data['ownerStatus'] ?? 'none';
      final activeMode = data['activeMode'] ?? 'user';

      setState(() {
        userRole = role;
      });

      if (!docSnap.exists) {
        await docRef.set({
          'nama': user.displayName ?? '',
          'email': user.email ?? '',
          'noTelepon': '',
          'alamat': '',
          'jenisKelamin': '',
          'fotoProfil': '',
          'role': 'user',
          'verified': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        setState(() => userRole = docSnap.data()!['role'] ?? "user");
      }

      if (userRole == "dokter") {
        Future.microtask(() {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeDokterScreen()),
          );
        });
        return;
      }

      // 🔥 GERBANG OWNER
      if (ownerStatus == 'approved' && activeMode == 'owner') {
        Future.microtask(() {
          Navigator.pushReplacementNamed(
            context,
            '/owner-home', // ← route ke ProfileToko
          );
        });
        return;
      }


      setState(() => loading = false);
    } catch (e) {
      debugPrint('❌ Error: $e');
      setState(() => loading = false);
    }
  }

  Future<void> _openProfileEdit(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ProfileEditScreen()));
    _loadUserData();
  }

  /*Future<void> _logoutUser(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/signin', (_) => false);
  }*/

  // ============================================================
  // UI HOME RESPONSIVE
  // ============================================================
  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AdminProvider>().isAdmin;

    final bottomInset = MediaQuery.of(context).padding.bottom;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F4FC),

        body: SafeArea(
          bottom: true,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: 80 + bottomInset,
              ), //🔥 Anti ketabrak navbar
              child: Column(
                children: [
                  // HEADER ==================================
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () => _openProfileEdit(context),
                              borderRadius: BorderRadius.circular(50),
                              child: const CircleAvatar(
                                radius: 22,
                                backgroundColor: Color(0xFFD0B3F3),
                                child: Icon(
                                  Icons.person,
                                  color: Colors.black,
                                  size: 24,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),

                            StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(FirebaseAuth.instance.currentUser!.uid)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData ||
                                    !snapshot.data!.exists) {
                                  return _infoCard(
                                    title: 'Memuat...',
                                    subtitle: '',
                                  );
                                }
                                final data =
                                    snapshot.data!.data()
                                        as Map<String, dynamic>;
                                return _infoCard(
                                  title: data['nama'] ?? 'Pengguna',
                                  subtitle: data['role'] ?? 'user',
                                );
                              },
                            ),
                          ],
                        ),

                        /*IconButton(
                          icon: const Icon(
                            Icons.logout,
                            color: Colors.black,
                            size: 26,
                          ),
                          onPressed: () => _logoutUser(context),
                        ),*/
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Image.asset(
                    'assets/images/logo.png',
                    width: 120,
                    height: 120,
                  ),

                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(FirebaseAuth.instance.currentUser?.uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || !snapshot.data!.exists) {
                        return const SizedBox.shrink();
                      }
                      final data =
                          snapshot.data!.data() as Map<String, dynamic>;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          "Selamat datang kembali, ${data['nama']} 🌸",
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // MENU LIST ================================
                  _menuButton(
                    context: context,
                    title: "Lit–Learn",
                    image: "assets/images/LitLearn.png",
                    route: "/learn",
                  ),
                  const SizedBox(height: 30),
                  _menuButton(
                    context: context,
                    title: "Lit–Chat",
                    image: "assets/images/LitChat.png",
                    route: "/litchat",
                  ),
                  const SizedBox(height: 30),
                  _menuButton(
                    context: context,
                    title: "Lit–Mart",
                    image: "assets/images/LitMart.png",
                    route: "/mart",
                  ),

                  if (isAdmin) ...[
                    const SizedBox(height: 30),
                    _menuButton(
                      context: context,
                      title: "Admin Panel",
                      image: "assets/images/admin.png",
                      route: "/adminpanel",
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        // =========================================================
        // 🔥 BOTTOM NAVBAR (FIX OVERFLOW, NAV CLEAN)
        // =========================================================

      ),
    );
  }

  // ============================================================
  // INFO KARTU
  // ============================================================
  Widget _infoCard({required String title, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle,
                style: const TextStyle(fontSize: 10.5, color: Colors.black54),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // CARD MENU UTAMA
  // ============================================================
  Widget _menuButton({
    required BuildContext context,
    required String title,
    required String image,
    required String route,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 26),
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
          image: DecorationImage(
            image: AssetImage(image),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(.25),
              BlendMode.darken,
            ),
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // 🔥 NAV ITEM FINAL PUNYA KAMU
  // ============================================================
}
