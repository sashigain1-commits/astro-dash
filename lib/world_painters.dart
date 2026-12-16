import 'dart:math';
import 'package:flutter/material.dart';
import 'game_data.dart';

class TocaCharacterPainter extends CustomPainter {
  final AvatarOutfit outfit;
  final bool isHappy;
  final String? heldEmoji;

  TocaCharacterPainter({
    required this.outfit,
    this.isHappy = true,
    this.heldEmoji,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.94), width: w * 0.56, height: h * 0.09),
      Paint()..color = Colors.black26,
    );

    final legPaint = Paint()..color = const Color(0xFF2B2D42);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.36, h * 0.76, w * 0.1, h * 0.16), const Radius.circular(8)),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.54, h * 0.76, w * 0.1, h * 0.16), const Radius.circular(8)),
      legPaint,
    );

    final shirtPaint = Paint()..color = outfit.shirtColor;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.52, w * 0.44, h * 0.28),
      const Radius.circular(18),
    );
    canvas.drawRRect(bodyRect, shirtPaint);

    final skinPaint = Paint()..color = const Color(0xFFFFD6BA);
    canvas.drawCircle(Offset(w * 0.24, h * 0.64), w * 0.075, skinPaint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.64), w * 0.075, skinPaint);

    final hairPaint = Paint()..color = outfit.hairColor;
    canvas.drawCircle(Offset(w * 0.5, h * 0.33), w * 0.27, hairPaint);

    canvas.drawCircle(Offset(w * 0.5, h * 0.36), w * 0.23, skinPaint);

    final bangPath = Path()
      ..moveTo(w * 0.27, h * 0.32)
      ..quadraticBezierTo(w * 0.5, h * 0.12, w * 0.73, h * 0.32)
      ..quadraticBezierTo(w * 0.5, h * 0.25, w * 0.27, h * 0.32)
      ..close();
    canvas.drawPath(bangPath, hairPaint);

    final blushPaint = Paint()..color = const Color(0xFFFF758F).withOpacity(0.55);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.37, h * 0.41), width: w * 0.08, height: h * 0.04), blushPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.63, h * 0.41), width: w * 0.08, height: h * 0.04), blushPaint);

    final eyePaint = Paint()..color = const Color(0xFF1D1E2C);
    canvas.drawCircle(Offset(w * 0.41, h * 0.36), w * 0.028, eyePaint);
    canvas.drawCircle(Offset(w * 0.59, h * 0.36), w * 0.028, eyePaint);
    canvas.drawCircle(Offset(w * 0.418, h * 0.352), w * 0.01, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.598, h * 0.352), w * 0.01, Paint()..color = Colors.white);

    final smilePaint = Paint()
      ..color = const Color(0xFF1D1E2C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final smileRect = Rect.fromCenter(center: Offset(w * 0.5, h * 0.42), width: w * 0.12, height: h * 0.07);
    canvas.drawArc(smileRect, 0.15 * pi, 0.7 * pi, false, smilePaint);

    if (outfit.hatType == 'grad') {
      final capPaint = Paint()..color = const Color(0xFF1A1A2E);
      final capPath = Path()
        ..moveTo(w * 0.5, h * 0.06)
        ..lineTo(w * 0.78, h * 0.14)
        ..lineTo(w * 0.5, h * 0.21)
        ..lineTo(w * 0.22, h * 0.14)
        ..close();
      canvas.drawPath(capPath, capPaint);
      canvas.drawLine(
        Offset(w * 0.72, h * 0.15),
        Offset(w * 0.75, h * 0.26),
        Paint()..color = const Color(0xFFFFBE0B)..strokeWidth = 2.5,
      );
    } else if (outfit.hatType == 'crown') {
      final crownPaint = Paint()..color = const Color(0xFFFFBE0B);
      final crownPath = Path()
        ..moveTo(w * 0.34, h * 0.16)
        ..lineTo(w * 0.37, h * 0.06)
        ..lineTo(w * 0.45, h * 0.13)
        ..lineTo(w * 0.5, h * 0.04)
        ..lineTo(w * 0.55, h * 0.13)
        ..lineTo(w * 0.63, h * 0.06)
        ..lineTo(w * 0.66, h * 0.16)
        ..close();
      canvas.drawPath(crownPath, crownPaint);
    } else if (outfit.hatType == 'ears') {
      final earPaint = Paint()..color = Colors.white;
      final innerEar = Paint()..color = const Color(0xFFFF8FA3);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.34, h * 0.02, w * 0.09, h * 0.18), const Radius.circular(10)), earPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.57, h * 0.02, w * 0.09, h * 0.18), const Radius.circular(10)), earPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.365, h * 0.05, w * 0.04, h * 0.12), const Radius.circular(6)), innerEar);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.595, h * 0.05, w * 0.04, h * 0.12), const Radius.circular(6)), innerEar);
    }
  }

  @override
  bool shouldRepaint(covariant TocaCharacterPainter oldDelegate) =>
      oldDelegate.outfit.id != outfit.id || oldDelegate.isHappy != isHappy || oldDelegate.heldEmoji != heldEmoji;
}

class BalanceScalePainter extends CustomPainter {
  final int leftWeight;
  final int rightWeight;

  BalanceScalePainter({required this.leftWeight, required this.rightWeight});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final woodPaint = Paint()..color = const Color(0xFF8D5524);
    final goldPaint = Paint()..color = const Color(0xFFFFBE0B);

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.32, h * 0.84, w * 0.36, h * 0.1), const Radius.circular(8)),
      woodPaint,
    );
    canvas.drawRect(Rect.fromLTWH(w * 0.47, h * 0.28, w * 0.06, h * 0.56), woodPaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.28), 10, goldPaint);

    final diff = (rightWeight - leftWeight).clamp(-10, 10);
    final angle = diff * 0.032;

    canvas.save();
    canvas.translate(w * 0.5, h * 0.28);
    canvas.rotate(angle);

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w * 0.74, height: 10), const Radius.circular(5)),
      goldPaint,
    );

    final stringPaint = Paint()..color = Colors.white70..strokeWidth = 2;
    canvas.drawLine(Offset(-w * 0.33, 0), Offset(-w * 0.33, h * 0.22), stringPaint);
    canvas.drawLine(Offset(w * 0.33, 0), Offset(w * 0.33, h * 0.22), stringPaint);

    final panPaint = Paint()..color = leftWeight == rightWeight && leftWeight > 0 ? const Color(0xFF06D6A0) : const Color(0xFF4CC9F0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-w * 0.33, h * 0.24), width: w * 0.26, height: 12), const Radius.circular(6)),
      panPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.33, h * 0.24), width: w * 0.26, height: 12), const Radius.circular(6)),
      panPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BalanceScalePainter oldDelegate) =>
      oldDelegate.leftWeight != leftWeight || oldDelegate.rightWeight != rightWeight;
}
