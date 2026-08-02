import 'package:flutter/material.dart';

/// Reusable StyleHub logo widget.
/// Use [size] to control the diameter of the circle.
/// Use [primaryColor] to tint the circle — defaults to the theme primary.
class StyleHubLogo extends StatelessWidget {
  final double size;
  final Color? primaryColor;

  const StyleHubLogo({super.key, this.size = 120, this.primaryColor});

  @override
  Widget build(BuildContext context) {
    final color = primaryColor ?? Theme.of(context).primaryColor;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter(color: color)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final Color color;
  const _LogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // ── Circle background ────────────────────────────────────────────
    final circlePaint = Paint()..color = color;
    canvas.drawCircle(Offset(cx, cy), r, circlePaint);

    // Slight inner shadow ring for depth
    final ringPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025;
    canvas.drawCircle(Offset(cx, cy), r * 0.88, ringPaint);

    // ── Shopping bag ────────────────────────────────────────────────
    final bagLeft = cx - size.width * 0.22;
    final bagTop = cy - size.height * 0.05;
    final bagWidth = size.width * 0.44;
    final bagHeight = size.height * 0.37;
    final bagRadius = size.width * 0.06;

    final bagPaint = Paint()..color = Colors.white;
    final bagRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bagLeft, bagTop, bagWidth, bagHeight),
      Radius.circular(bagRadius),
    );
    canvas.drawRRect(bagRect, bagPaint);

    // Bag fold line
    final foldPaint = Paint()
      ..color = color.withOpacity(0.35)
      ..strokeWidth = size.width * 0.015;
    canvas.drawLine(
      Offset(bagLeft, bagTop + bagHeight * 0.22),
      Offset(bagLeft + bagWidth, bagTop + bagHeight * 0.22),
      foldPaint,
    );

    // Bag handle
    final handlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round;
    final handlePath = Path()
      ..moveTo(cx - bagWidth * 0.25, bagTop)
      ..cubicTo(
        cx - bagWidth * 0.25,
        bagTop - bagHeight * 0.42,
        cx + bagWidth * 0.25,
        bagTop - bagHeight * 0.42,
        cx + bagWidth * 0.25,
        bagTop,
      );
    canvas.drawPath(handlePath, handlePaint);

    // ── Crown ────────────────────────────────────────────────────────
    final crownColor = const Color(0xFFFFD700);
    final crownPaint = Paint()..color = crownColor;

    // Crown sits on top of the bag
    final crownBottom = bagTop + bagHeight * 0.08;
    final crownTop = crownBottom - bagHeight * 0.52;
    final crownLeft = cx - bagWidth * 0.30;
    final crownRight = cx + bagWidth * 0.30;
    final crownWidth = crownRight - crownLeft;

    // Crown base rectangle
    final baseHeight = (crownBottom - crownTop) * 0.32;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          crownLeft,
          crownBottom - baseHeight,
          crownWidth,
          baseHeight,
        ),
        Radius.circular(size.width * 0.02),
      ),
      crownPaint,
    );

    // Crown three points (triangles)
    final pointHeight = (crownBottom - crownTop) * 0.75;
    final pointBase = crownBottom - baseHeight;

    // Left point
    final leftPoint = Path()
      ..moveTo(crownLeft, pointBase)
      ..lineTo(crownLeft + crownWidth * 0.18, pointBase - pointHeight * 0.55)
      ..lineTo(crownLeft + crownWidth * 0.36, pointBase)
      ..close();
    canvas.drawPath(leftPoint, crownPaint);

    // Middle point (tallest)
    final midPoint = Path()
      ..moveTo(crownLeft + crownWidth * 0.30, pointBase)
      ..lineTo(cx, pointBase - pointHeight)
      ..lineTo(crownLeft + crownWidth * 0.70, pointBase)
      ..close();
    canvas.drawPath(midPoint, crownPaint);

    // Right point
    final rightPoint = Path()
      ..moveTo(crownLeft + crownWidth * 0.64, pointBase)
      ..lineTo(crownLeft + crownWidth * 0.82, pointBase - pointHeight * 0.55)
      ..lineTo(crownRight, pointBase)
      ..close();
    canvas.drawPath(rightPoint, crownPaint);

    // Crown gems (red circles on tips)
    final gemPaint = Paint()..color = const Color(0xFFFF6B6B);
    final gemR = size.width * 0.035;
    canvas.drawCircle(
      Offset(crownLeft + crownWidth * 0.18, pointBase - pointHeight * 0.55),
      gemR,
      gemPaint,
    );
    canvas.drawCircle(
      Offset(cx, pointBase - pointHeight),
      gemR * 1.1,
      gemPaint,
    );
    canvas.drawCircle(
      Offset(crownLeft + crownWidth * 0.82, pointBase - pointHeight * 0.55),
      gemR,
      gemPaint,
    );

    // Small dots on crown base
    final dotPaint = Paint()..color = color.withOpacity(0.6);
    final dotR = size.width * 0.022;
    final dotY = crownBottom - baseHeight * 0.5;
    canvas.drawCircle(Offset(cx - crownWidth * 0.18, dotY), dotR, dotPaint);
    canvas.drawCircle(Offset(cx, dotY), dotR, dotPaint);
    canvas.drawCircle(Offset(cx + crownWidth * 0.18, dotY), dotR, dotPaint);
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.color != color;
}
