import 'package:flutter/material.dart';

// IMPORT HALAMAN
import 'home_screen.dart';
import '../lit_learn/lit_learn.dart';
import '../lit_chat/litchat_screen.dart';
import 'LitMart/lit_mart_screen.dart';
import 'more_page.dart';

const double navHeight = 76;

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    LitLearnScreen(),
    LitChatScreen(),
    LitMartScreen1(), // 🔥 masih kosong gapapa
    MorePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F4FC),

      body: Padding(
        padding: const EdgeInsets.only(bottom: navHeight),
        child: IndexedStack(index: _currentIndex, children: _pages),
      ),

      bottomNavigationBar: SafeArea(
        top: false, // ❗ penting, biar ga ganggu status bar
        child: SizedBox(
          height: navHeight,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _navItem(
                  icon: Icons.home_filled,
                  label: "Home",
                  active: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _navItem(
                  icon: Icons.menu_book_rounded,
                  label: "Learn",
                  active: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _navItem(
                  icon: Icons.chat_bubble,
                  label: "Chat",
                  active: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                _navItem(
                  icon: Icons.shopping_bag,
                  label: "Mart",
                  active: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
                _navItem(
                  icon: Icons.more_horiz,
                  label: "More",
                  active: _currentIndex == 4,
                  onTap: () => setState(() => _currentIndex = 4),
                ),
              ],
            ),
          ),
        ) 
      ),
    );
  }

  // ================= NAV ITEM =================
  Widget _navItem({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: active ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Icon(
              icon,
              size: 24,
              color: active ? const Color(0xFF7B4EFF) : Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: active ? const Color(0xFF7B4EFF) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
