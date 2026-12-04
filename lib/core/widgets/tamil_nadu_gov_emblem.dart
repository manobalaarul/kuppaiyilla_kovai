import 'package:flutter/material.dart';

/// Crisp, standalone vector representation of the official
/// Tamil Nadu Government Seal / Emblem (தமிழ்நாடு அரசு சின்னம்)
class TamilNaduGovEmblem extends StatelessWidget {
  final double size;
  final bool showOuterRing;
  final Color? primaryColor;

  const TamilNaduGovEmblem({
    super.key,
    this.size = 76,
    this.showOuterRing = true,
    this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _GovEmblemPainter(
          primaryColor: primaryColor ?? const Color(0xFF00796B),
        ),
      ),
    );
  }
}

class _GovEmblemPainter extends CustomPainter {
  final Color primaryColor;

  _GovEmblemPainter({required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Outer Ring (Primary Emblem Accent)
    final ringPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055;
    canvas.drawCircle(center, radius * 0.90, ringPaint);

    // 2. Gold Inner Accent Ring
    final goldRingPaint = Paint()
      ..color = const Color(0xFFD4AF37)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02;
    canvas.drawCircle(center, radius * 0.81, goldRingPaint);

    // 3. Central Temple Gopuram (Iconic Srivilliputhur Andal Temple Gopuram)
    final gopuramPaint = Paint()
      ..color = const Color(0xFFD97706) // Golden ochre
      ..style = PaintingStyle.fill;

    final gopuramPath = Path();
    final topY = size.height * 0.22;
    final baseY = size.height * 0.70;
    final w = size.width;

    // Kalasam (Top spire)
    gopuramPath.moveTo(center.dx, topY - size.height * 0.04);
    gopuramPath.lineTo(center.dx - w * 0.03, topY);
    gopuramPath.lineTo(center.dx + w * 0.03, topY);
    gopuramPath.close();

    // Tier 1 (top)
    gopuramPath.moveTo(center.dx - w * 0.08, topY + size.height * 0.01);
    gopuramPath.lineTo(center.dx + w * 0.08, topY + size.height * 0.01);
    gopuramPath.lineTo(center.dx + w * 0.11, topY + size.height * 0.10);
    gopuramPath.lineTo(center.dx - w * 0.11, topY + size.height * 0.10);
    gopuramPath.close();

    // Tier 2 (middle)
    gopuramPath.moveTo(center.dx - w * 0.13, topY + size.height * 0.11);
    gopuramPath.lineTo(center.dx + w * 0.13, topY + size.height * 0.11);
    gopuramPath.lineTo(center.dx + w * 0.17, topY + size.height * 0.23);
    gopuramPath.lineTo(center.dx - w * 0.17, topY + size.height * 0.23);
    gopuramPath.close();

    // Tier 3 (base)
    gopuramPath.moveTo(center.dx - w * 0.19, topY + size.height * 0.24);
    gopuramPath.lineTo(center.dx + w * 0.19, topY + size.height * 0.24);
    gopuramPath.lineTo(center.dx + w * 0.23, baseY);
    gopuramPath.lineTo(center.dx - w * 0.23, baseY);
    gopuramPath.close();

    canvas.drawPath(gopuramPath, gopuramPaint);

    // Architectural details (Tiers horizontal ribs)
    final detailPaint = Paint()
      ..color = const Color(0xFFB45309)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.015;

    canvas.drawLine(
      Offset(center.dx - w * 0.10, topY + size.height * 0.06),
      Offset(center.dx + w * 0.10, topY + size.height * 0.06),
      detailPaint,
    );
    canvas.drawLine(
      Offset(center.dx - w * 0.15, topY + size.height * 0.17),
      Offset(center.dx + w * 0.15, topY + size.height * 0.17),
      detailPaint,
    );
    canvas.drawLine(
      Offset(center.dx - w * 0.21, topY + size.height * 0.31),
      Offset(center.dx + w * 0.21, topY + size.height * 0.31),
      detailPaint,
    );

    // Temple Gopuram Gateway Door
    final doorPaint = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.fill;
    final doorRect = Rect.fromCenter(
      center: Offset(center.dx, baseY - size.height * 0.06),
      width: w * 0.10,
      height: size.height * 0.12,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(doorRect, Radius.circular(w * 0.05)),
      doorPaint,
    );

    // 4. Ashoka Lion Capital (Base pedestal in Red / White)
    final pedestalPaint = Paint()
      ..color = const Color(0xFFDC2626) // Indian national red accent
      ..style = PaintingStyle.fill;
    final pedestalRect = Rect.fromCenter(
      center: Offset(center.dx, baseY + size.height * 0.03),
      width: w * 0.30,
      height: size.height * 0.05,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(pedestalRect, Radius.circular(w * 0.02)),
      pedestalPaint,
    );

    // Indian flag tri-color accent strip
    final saffronPaint = Paint()..color = const Color(0xFFFF9933);
    final whitePaint = Paint()..color = Colors.white;
    final greenPaint = Paint()..color = const Color(0xFF138808);

    final flagW = w * 0.24;
    final flagH = size.height * 0.015;
    final flagTop = baseY + size.height * 0.06;

    canvas.drawRect(
      Rect.fromLTWH(center.dx - flagW / 2, flagTop, flagW / 3, flagH),
      saffronPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(center.dx - flagW / 6, flagTop, flagW / 3, flagH),
      whitePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(center.dx + flagW / 6, flagTop, flagW / 3, flagH),
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GovEmblemPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor;
}

