import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The etched arcs sit behind the content on all three money surfaces.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.child, this.cool = false});
  final Widget child;
  final bool cool;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: cool
                ? const [
                    Color(0xff0b0e0a),
                    Color(0xff141c12),
                    Color(0xff1a2515),
                  ]
                : const [
                    Color(0xff0b1009),
                    Color(0xff131d0d),
                    Color(0xff1f2f13),
                  ],
          ),
        ),
        child: CustomPaint(
          painter: _Engraving(),
          child: Padding(padding: const EdgeInsets.all(22), child: child),
        ),
      ),
    );
  }
}

class _Engraving extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0x38b6ff00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.save();
    canvas.translate(size.width * 1.02, size.height * .38);
    canvas.rotate(-math.pi / 5);
    for (var i = 0; i < 20; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 70 + i * 10,
          height: 125 + i * 15,
        ),
        pen,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Engraving oldDelegate) => false;
}
