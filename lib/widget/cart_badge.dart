import 'package:flutter/material.dart';

// Gabungkan semua cart yang ingin dihitung di badge:
import '../services/cart_service.dart';        // cart global/sunscreen
//import '../services/cart_toner_service.dart';  // cart toner
// Kalau punya cart lain, tinggal un-comment:
// import '../services/cart_masker_service.dart';
// import '../services/cart_cleaning_service.dart';
// import '../services/cart_pelembab_service.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({
    super.key,
    this.onTap,
    this.asChip = false,                // true = ada label "Tas", false = hanya ikon
    this.background = const Color(0xFFD7CBFF),
    this.iconColor = Colors.black,
    this.elevation = 0,
    this.compact = false,
    this.showLabel = true,              // bisa matikan label walau asChip = true
  });

  /// Aksi ketika di-tap. Jika null -> pushNamed('/cart')
  final VoidCallback? onTap;

  /// Tipe tampilan: chip dengan label "Tas" atau ikon saja.
  final bool asChip;

  final Color background;
  final Color iconColor;
  final double elevation;
  final bool compact;
  final bool showLabel;

  int _totalCount() {
    int c = 0;
    c += CartService.instance.itemCount;
    c += CartService.instance.itemCount;
    // c += MaskerCartService.instance.itemCount;
    // c += CleaningCartService.instance.itemCount;
    // c += PelembabCartService.instance.itemCount;
    return c;
  }

  @override
  Widget build(BuildContext context) {
    // Dengarkan semua cart agar badge auto-update
    final listenable = Listenable.merge([
      CartService.instance,
      CartService.instance,
      // MaskerCartService.instance, CleaningCartService.instance, PelembabCartService.instance,
    ]);

    return Material(
      color: Colors.transparent,
      elevation: elevation,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedBuilder(
        animation: listenable,
        builder: (_, __) {
          final count = _totalCount();

          final child = asChip
              ? _Chip(background: background, iconColor: iconColor, compact: compact, showLabel: showLabel)
              : _IconCircle(background: background, iconColor: iconColor);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              InkWell(
                onTap: onTap ?? () => Navigator.pushNamed(context, '/cart'),
                borderRadius: BorderRadius.circular(999),
                child: child,
              ),
              if (count > 0)
                Positioned(
                  right: -6,
                  top: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.background,
    required this.iconColor,
    required this.compact,
    required this.showLabel,
  });

  final Color background;
  final Color iconColor;
  final bool compact;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: showLabel ? 10 : 12, vertical: compact ? 4 : 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_bag_outlined, size: compact ? 16 : 18, color: iconColor),
          if (showLabel) ...[
            const SizedBox(width: 6),
            Text('Tas', style: TextStyle(fontSize: compact ? 11 : 12, fontWeight: FontWeight.w700, color: iconColor)),
          ],
        ],
      ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  const _IconCircle({required this.background, required this.iconColor});
  final Color background;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(Icons.shopping_bag_outlined, color: iconColor),
    );
  }
}