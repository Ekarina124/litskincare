import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileDokterScreen extends StatefulWidget {
  const ProfileDokterScreen({super.key});

  @override
  State<ProfileDokterScreen> createState() => _ProfileDokterScreenState();
}

class _ProfileDokterScreenState extends State<ProfileDokterScreen> {
  bool isOnline = false;
  int bottomIndex = 2;

  String nama = "";
  String spesialis = "";
  String foto = "";
  int harga = 0;

  @override
  void initState() {
    super.initState();
    _loadDataDokter();
  }

  Future<void> _loadDataDokter() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    if (!doc.exists) return;

    final d = doc.data()!;

    setState(() {
      nama = d["nama"] ?? "-";
      spesialis = d["spesialis"] ?? "-";
      foto = d["fotoProfil"] ?? "";
      harga = d["tarif"] ?? 0;
      isOnline = d["isOnline"] ?? false;
    });
  }

  Future<void> _updateOnlineStatus(bool v) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => isOnline = v);

    await FirebaseFirestore.instance.collection("users").doc(uid).update({
      "isOnline": v,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2ECF8),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 16),
                      _buildProfile(),
                      const SizedBox(height: 20),
                      _buildPriceCard(),
                      const SizedBox(height: 28),
                      _buildMenu(),
                      const SizedBox(height: 32),

                      _buildLogoutButton(),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),

      // ⭐ Fix navigasi: Sama seperti HomeDokter
      bottomNavigationBar: SafeArea(top: false, child: _buildBottomNav()),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Switch(
              value: isOnline,
              activeColor: Colors.green,
              onChanged: _updateOnlineStatus,
            ),
          ),
          const Spacer(),
          SizedBox(
            height: 50,
            child: Image.asset(
              "assets/images/logo.png",
              errorBuilder: (_, __, ___) => const Icon(Icons.blur_on),
            ),
          ),
        ],
      ),
    );
  }

  // ================= PROFILE =================
  Widget _buildProfile() {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundImage: foto.isNotEmpty
              ? NetworkImage(foto)
              : const AssetImage("assets/dokter.png") as ImageProvider,
        ),
        const SizedBox(height: 10),
        Text(
          nama,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(spesialis, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }

  // ================= PRICE CARD =================
  Widget _buildPriceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFDFF6E3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        "Rp ${harga.toStringAsFixed(0)}",
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
      ),
    );
  }

  // ================= MENU =================
  Widget _buildMenu() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _menuItem(
            icon: Icons.account_box_outlined,
            title: "Informasi Akun & Profesionalisme",
            onTap: () => Navigator.pushNamed(context, "/verifikasiDokter"),
          ),
          const SizedBox(height: 10),

          _menuItem(
            icon: Icons.calendar_month_outlined,
            title: "Manajemen Jadwal Praktik",
            onTap: () => Navigator.pushNamed(context, "/manajemenJadwal"),
          ),
          const SizedBox(height: 10),

          _menuItem(
            icon: Icons.account_balance_wallet_outlined,
            title: "Finansial",
            onTap: () => Navigator.pushNamed(context, "/finansial"),
          ),
          const SizedBox(height: 10),

          _menuItem(
            icon: Icons.headset_mic_outlined,
            title: "Bantuan & Dukungan",
            onTap: () => Navigator.pushNamed(context, "/bantuan"),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.logout),
          label: const Text(
            "Logout",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          onPressed: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text("Konfirmasi Logout"),
                content: const Text("Yakin ingin keluar dari akun ini?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("Batal"),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text("Logout"),
                  ),
                ],
              ),
            );

            if (confirm == true) {
              _logout();
            }
          },
        ),
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Row(
            children: [
              Icon(icon, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  // ================= NAVIGATION BOTTOM (SAMA seperti HomeDokter) =================
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: bottomIndex,
      onTap: (i) {
        if (i == bottomIndex) return;

        if (i == 0) {
          Navigator.pushReplacementNamed(context, '/homeDokter');
        } else if (i == 1) {
          Navigator.pushReplacementNamed(context, '/chatListDokter');
        } else if (i == 2) {
          // sudah di profile, diam
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today_outlined),
          label: 'Jadwal',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          label: 'Chat',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profil',
        ),
      ],
    );
  }

  Future<void> _logout() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid != null) {
      await FirebaseFirestore.instance.collection("users").doc(uid).update({
        "isOnline": false,
      });
    }
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/signin', // ganti sesuai route login kamu
      (route) => false,
    );
  }
}
