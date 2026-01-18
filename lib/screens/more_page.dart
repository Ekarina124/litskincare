import 'package:flutter/material.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f6ff),
      appBar: AppBar(
        title: const Text(
          "More",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.8,
      ),

      body: SafeArea(
        bottom: true, // ⬅️ INI YANG BIKIN GA KETIMPA NAV HP
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ================= PROFILE HEADER =================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                    color: Colors.black.withOpacity(0.05),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.purple[200],
                    backgroundImage: const NetworkImage(
                      "https://i.pravatar.cc/150?img=3",
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Kat",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "kat@gmail.com",
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.purple),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ================= ACCOUNT =================
            sectionTitle("Account"),
            menuTile(Icons.person_outline, "Edit Profile", () {}),
            menuTile(Icons.lock_outline, "Change Password", () {}),

            const SizedBox(height: 28),

            // ================= SETTINGS =================
            sectionTitle("Settings"),
            menuTile(Icons.notifications_none, "Notifications", () {}),
            menuTile(Icons.dark_mode_outlined, "Theme Mode", () {}),
            menuTile(Icons.language, "Language", () {}),

            const SizedBox(height: 28),

            // ================= SUPPORT =================
            sectionTitle("Support"),
            menuTile(Icons.help_outline, "Help Center", () {}),
            menuTile(Icons.privacy_tip_outlined, "Privacy & Terms", () {}),
            menuTile(Icons.info_outline, "About App", () {}),

            const SizedBox(height: 35),

            // ================= LOGOUT =================
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Logout", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  // Title Section
  Widget sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }

  // Tile Item Reusable
  Widget menuTile(IconData icon, String title, Function() onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.purple, size: 22),
        title: Text(title, style: const TextStyle(fontSize: 15)),
        trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
