import 'package:flutter/material.dart';

class VariationImagePlaceholder extends StatelessWidget {
  final double size;

  const VariationImagePlaceholder({
    super.key,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    final List<Color> pastel = [
      const Color(0xFFFFD6E8), // pink lembut
      const Color(0xFFE5D9FA), // purple soft
      const Color(0xFFD4F1F4), // soft blue
      const Color(0xFFE0FAD7), // green soft
      const Color(0xFFFFF4D9), // yellow soft
    ];

    final color = (pastel..shuffle()).first;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.color_lens,
        size: 28,
        color: Colors.black45,
      ),
    );
  }
}