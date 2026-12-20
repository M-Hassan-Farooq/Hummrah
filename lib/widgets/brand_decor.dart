import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Decorative, purely visual building blocks for the Hummrah look:
/// logo mark, wordmark, city skyline, truck-art border and bunting.

/// Rounded square "h." logo tile.
class HummrahLogoMark extends StatelessWidget {
  const HummrahLogoMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(size * 0.24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'h',
            style: TextStyle(
              fontSize: size * 0.62,
              height: 1.0,
              fontWeight: FontWeight.w800,
              color: AppColors.onPrimary,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: size * 0.1),
            child: Container(
              width: size * 0.13,
              height: size * 0.13,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "hummrah" wordmark with the gold "mm".
class HummrahWordmark extends StatelessWidget {
  const HummrahWordmark({super.key, this.fontSize = 36});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: AppColors.onPrimary,
      height: 1.1,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: const [
          TextSpan(text: 'hu'),
          TextSpan(text: 'mm', style: TextStyle(color: AppColors.gold)),
          TextSpan(text: 'rah'),
        ],
      ),
    );
  }
}

/// Faded city skyline silhouette (domes, minarets and a tower).
class SkylineSilhouette extends StatelessWidget {
  const SkylineSilhouette({
    super.key,
    this.height = 160,
    this.color,
    this.towerColor,
  });

  final double height;
  final Color? color;
  final Color? towerColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SkylinePainter(
          color: color ?? AppColors.onPrimary.withValues(alpha: 0.12),
          towerColor: towerColor ?? AppColors.maroon.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

class _SkylinePainter extends CustomPainter {
  _SkylinePainter({required this.color, required this.towerColor});

  final Color color;
  final Color towerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = color;

    // Base wall
    canvas.drawRect(Rect.fromLTWH(0, h * 0.72, w, h * 0.28), paint);

    void dome(double cx, double r, double baseY) {
      canvas.drawRect(
        Rect.fromLTWH(cx - r, baseY, r * 2, h - baseY),
        paint,
      );
      final path = Path()
        ..moveTo(cx - r, baseY)
        ..quadraticBezierTo(cx - r, baseY - r * 1.25, cx, baseY - r * 1.5)
        ..quadraticBezierTo(cx + r, baseY - r * 1.25, cx + r, baseY)
        ..close();
      canvas.drawPath(path, paint);
      canvas.drawRect(
        Rect.fromLTWH(cx - 1, baseY - r * 1.5 - r * 0.35, 2, r * 0.35),
        paint,
      );
    }

    void minaret(double cx, double width, double topY) {
      canvas.drawRect(
        Rect.fromLTWH(cx - width / 2, topY, width, h - topY),
        paint,
      );
      final cap = Path()
        ..moveTo(cx - width * 0.8, topY)
        ..quadraticBezierTo(cx, topY - width * 1.8, cx + width * 0.8, topY)
        ..close();
      canvas.drawPath(cap, paint);
      canvas.drawRect(
        Rect.fromLTWH(cx - width * 0.8, topY + (h - topY) * 0.3, width * 1.6, 3),
        paint,
      );
    }

    dome(w * 0.16, w * 0.09, h * 0.62);
    dome(w * 0.84, w * 0.09, h * 0.62);
    dome(w * 0.32, w * 0.06, h * 0.68);
    dome(w * 0.68, w * 0.06, h * 0.68);
    minaret(w * 0.05, w * 0.025, h * 0.3);
    minaret(w * 0.95, w * 0.025, h * 0.3);
    minaret(w * 0.24, w * 0.02, h * 0.42);
    minaret(w * 0.76, w * 0.02, h * 0.42);

    // Central tower
    final tower = Paint()..color = towerColor;
    final cx = w * 0.5;
    final towerPath = Path()
      ..moveTo(cx - w * 0.07, h)
      ..lineTo(cx - w * 0.025, h * 0.35)
      ..lineTo(cx + w * 0.025, h * 0.35)
      ..lineTo(cx + w * 0.07, h)
      ..close();
    canvas.drawPath(towerPath, tower);
    canvas.drawRect(
      Rect.fromLTWH(cx - w * 0.04, h * 0.33, w * 0.08, h * 0.04),
      tower,
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - w * 0.012, h * 0.12, w * 0.024, h * 0.22),
      tower,
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - w * 0.004, h * 0.02, w * 0.008, h * 0.1),
      tower,
    );
    // Arch opening
    final arch = Paint()..color = color;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h),
        width: w * 0.07,
        height: h * 0.28,
      ),
      math.pi,
      math.pi,
      true,
      arch,
    );
  }

  @override
  bool shouldRepaint(covariant _SkylinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.towerColor != towerColor;
}

/// Colourful truck-art style scalloped border strip.
class TruckArtBorder extends StatelessWidget {
  const TruckArtBorder({super.key, this.height = 14});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _TruckArtPainter()),
    );
  }
}

class _TruckArtPainter extends CustomPainter {
  static const _colors = [
    Color(0xFFD9A93A),
    Color(0xFFA32638),
    Color(0xFF1F7A8C),
    Color(0xFF17693F),
    Color(0xFFE07A2E),
    Color(0xFF6C3FA0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final r = h * 0.95;
    final step = r * 1.6;
    var i = 0;
    for (double x = 0; x < size.width + r; x += step) {
      for (var ring = 0; ring < 3; ring++) {
        final paint = Paint()
          ..color = _colors[(i + ring * 2) % _colors.length];
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, h), radius: r * (1 - ring * 0.3)),
          math.pi,
          math.pi,
          true,
          paint,
        );
      }
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Thin row of small colourful bunting triangles.
class BuntingStrip extends StatelessWidget {
  const BuntingStrip({super.key, this.height = 6});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BuntingPainter()),
    );
  }
}

class _BuntingPainter extends CustomPainter {
  static const _colors = [
    Color(0xFFA32638),
    Color(0xFFD9A93A),
    Color(0xFF17693F),
    Color(0xFF1F7A8C),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = h * 1.4;
    var i = 0;
    for (double x = 0; x < size.width; x += w) {
      final path = Path()
        ..moveTo(x, 0)
        ..lineTo(x + w, 0)
        ..lineTo(x + w / 2, h)
        ..close();
      canvas.drawPath(path, Paint()..color = _colors[i % _colors.length]);
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Screen title with an Urdu subtitle underneath (e.g. "Profile / پروفائل").
class BilingualTitle extends StatelessWidget {
  const BilingualTitle({super.key, required this.title, required this.urdu});

  final String title;
  final String urdu;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          urdu,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.maroon,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}
