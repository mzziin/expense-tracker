import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The etched arcs sit behind the content on all three money surfaces.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.child, this.subtle = false});
  final Widget child;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: subtle
                ? const [
                    Color(0xff241f18),
                    Color(0xff34291a),
                    Color(0xff4c371a),
                  ]
                : const [
                    Color(0xffffd875),
                    Color(0xffffcb50),
                    Color(0xffffbf42),
                  ],
          ),
        ),
        child: CustomPaint(
          painter: _Engraving(
            subtle ? const Color(0x55ffcb50) : const Color(0x405b3a10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: subtle
                    ? const Color(0xfff7f3ec)
                    : const Color(0xff251b0d),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Engraving extends CustomPainter {
  const _Engraving(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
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
  bool shouldRepaint(_Engraving oldDelegate) => color != oldDelegate.color;
}
