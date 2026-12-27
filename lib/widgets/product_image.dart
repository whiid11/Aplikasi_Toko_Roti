import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:project/theme/app_theme.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageAsset,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String imageAsset;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (imageAsset.startsWith('illustration:')) {
      final kind = imageAsset.substring('illustration:'.length);
      content = _BakeryIllustration(kind: kind);
    } else {
      content = Image.asset(
        imageAsset,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => const _BakeryIllustration(kind: 'bread'),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}

class _BakeryIllustration extends StatelessWidget {
  const _BakeryIllustration({required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(kind);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
      ),
      child: CustomPaint(
        painter: _BakeryArtPainter(kind: kind),
        child: const SizedBox.expand(),
      ),
    );
  }

  List<Color> _paletteFor(String kind) {
    switch (kind) {
      case 'sourdough':
        return const [Color(0xFFF6E7D4), Color(0xFFE7CCA8)];
      case 'tiramisu':
        return const [Color(0xFFF3E5D8), Color(0xFFD8B899)];
      case 'latte':
        return const [Color(0xFFF7ECE0), Color(0xFFE3C4A2)];
      case 'danish':
        return const [Color(0xFFFFF0D9), Color(0xFFF0CFA0)];
      case 'matcha':
        return const [Color(0xFFEAF3E2), Color(0xFFC9DFB8)];
      default:
        return const [AppColors.surfaceWarm, Color(0xFFE5CEB6)];
    }
  }
}

class _BakeryArtPainter extends CustomPainter {
  const _BakeryArtPainter({required this.kind});

  final String kind;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final unit = math.min(size.width, size.height);

    // Subtle warm ceramic plate
    final plateShadow = Paint()
      ..color = AppColors.primaryDark.withValues(alpha: 0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + unit * 0.24),
        width: unit * 0.78,
        height: unit * 0.22,
      ),
      plateShadow,
    );

    final platePaint = Paint()..color = const Color(0xFFFFFCF7);
    final plateBorder = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final plateRect = Rect.fromCenter(
      center: Offset(cx, cy + unit * 0.19),
      width: unit * 0.74,
      height: unit * 0.20,
    );
    canvas.drawOval(plateRect, platePaint);
    canvas.drawOval(plateRect, plateBorder);

    switch (kind) {
      case 'sourdough':
        _paintSourdough(canvas, cx, cy, unit);
        break;
      case 'tiramisu':
        _paintTiramisu(canvas, cx, cy, unit);
        break;
      case 'latte':
        _paintLatte(canvas, cx, cy, unit);
        break;
      case 'danish':
        _paintDanish(canvas, cx, cy, unit);
        break;
      case 'matcha':
        _paintMatchaRoll(canvas, cx, cy, unit);
        break;
      default:
        _paintSourdough(canvas, cx, cy, unit);
    }
  }

  void _paintSourdough(Canvas canvas, double cx, double cy, double u) {
    final crust = Paint()..color = const Color(0xFFA96E3B);
    final highlight = Paint()..color = const Color(0xFFC98F59);
    final flour = Paint()
      ..color = const Color(0xFFFFF5E8).withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = u * 0.032
      ..strokeCap = StrokeCap.round;

    final loafRect = Rect.fromCenter(
      center: Offset(cx, cy + u * 0.04),
      width: u * 0.56,
      height: u * 0.36,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        loafRect,
        topLeft: Radius.circular(u * 0.22),
        topRight: Radius.circular(u * 0.22),
        bottomLeft: Radius.circular(u * 0.08),
        bottomRight: Radius.circular(u * 0.08),
      ),
      crust,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - u * 0.04, cy - u * 0.03),
        width: u * 0.42,
        height: u * 0.16,
      ),
      highlight,
    );

    for (var i = -1; i <= 1; i++) {
      final dx = i * u * 0.11;
      canvas.drawLine(
        Offset(cx + dx - u * 0.04, cy - u * 0.07),
        Offset(cx + dx + u * 0.04, cy + u * 0.05),
        flour,
      );
    }
  }

  void _paintTiramisu(Canvas canvas, double cx, double cy, double u) {
    final w = u * 0.48;
    final h = u * 0.36;
    final left = cx - w / 2;
    final top = cy - h / 2 + u * 0.03;

    final cocoa = Paint()..color = const Color(0xFF4E2A14);
    final cream = Paint()..color = const Color(0xFFFFF6E8);
    final sponge = Paint()..color = const Color(0xFF9C6644);

    final baseRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, w, h),
      Radius.circular(u * 0.04),
    );
    canvas.drawRRect(baseRect, cream);

    // Coffee sponge layers
    canvas.drawRect(Rect.fromLTWH(left, top + h * 0.28, w, h * 0.17), sponge);
    canvas.drawRect(Rect.fromLTWH(left, top + h * 0.68, w, h * 0.19), sponge);

    // Top cocoa layer
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, w, h * 0.15),
        topLeft: Radius.circular(u * 0.04),
        topRight: Radius.circular(u * 0.04),
      ),
      cocoa,
    );

    // Cream dollops on top
    for (var i = -1; i <= 1; i++) {
      canvas.drawCircle(
        Offset(cx + i * u * 0.13, top - u * 0.025),
        u * 0.05,
        cream,
      );
    }
  }

  void _paintLatte(Canvas canvas, double cx, double cy, double u) {
    final glassPath = Path()
      ..moveTo(cx - u * 0.17, cy - u * 0.22)
      ..lineTo(cx + u * 0.17, cy - u * 0.22)
      ..lineTo(cx + u * 0.13, cy + u * 0.22)
      ..lineTo(cx - u * 0.13, cy + u * 0.22)
      ..close();

    // Straw
    final straw = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = u * 0.026
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx + u * 0.05, cy - u * 0.34),
      Offset(cx - u * 0.02, cy + u * 0.10),
      straw,
    );

    // Milk body
    canvas.drawPath(glassPath, Paint()..color = const Color(0xFFFFF4E4));

    // Caramel bottom + espresso top clipped inside glass
    canvas.save();
    canvas.clipPath(glassPath);
    canvas.drawRect(
      Rect.fromLTWH(cx - u * 0.2, cy + u * 0.09, u * 0.4, u * 0.15),
      Paint()..color = const Color(0xFFB5651D),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - u * 0.2, cy - u * 0.18, u * 0.4, u * 0.14),
      Paint()..color = const Color(0xFF6F4E37),
    );
    // Ice cubes
    final ice = Paint()..color = Colors.white.withValues(alpha: 0.65);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx - u * 0.05, cy - u * 0.06),
          width: u * 0.09,
          height: u * 0.08,
        ),
        Radius.circular(u * 0.02),
      ),
      ice,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx + u * 0.06, cy - u * 0.03),
          width: u * 0.08,
          height: u * 0.08,
        ),
        Radius.circular(u * 0.02),
      ),
      ice,
    );
    canvas.restore();

    canvas.drawPath(
      glassPath,
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintDanish(Canvas canvas, double cx, double cy, double u) {
    final pastry = Paint()..color = const Color(0xFFC8843B);
    final inner = Paint()..color = const Color(0xFFE6A95C);
    final cheese = Paint()..color = const Color(0xFFFFF1B8);
    final gold = Paint()..color = const Color(0xFFE5A436);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + u * 0.04),
          width: u * 0.46,
          height: u * 0.34,
        ),
        Radius.circular(u * 0.10),
      ),
      pastry,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + u * 0.03),
          width: u * 0.38,
          height: u * 0.26,
        ),
        Radius.circular(u * 0.08),
      ),
      inner,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + u * 0.03),
        width: u * 0.26,
        height: u * 0.18,
      ),
      cheese,
    );
    // Cheese crust specks
    for (final offset in [
      Offset(-0.05, 0.0),
      Offset(0.04, -0.02),
      Offset(0.01, 0.05),
    ]) {
      canvas.drawCircle(
        Offset(cx + offset.dx * u, cy + offset.dy * u),
        u * 0.018,
        gold,
      );
    }
  }

  void _paintMatchaRoll(Canvas canvas, double cx, double cy, double u) {
    final matchaOuter = Paint()..color = const Color(0xFF5D8A48);
    final matchaLight = Paint()..color = const Color(0xFF7AA962);
    final cream = Paint()..color = const Color(0xFFFFFAF0);
    final spiral = Paint()
      ..color = const Color(0xFF4C763B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = u * 0.035
      ..strokeCap = StrokeCap.round;

    final center = Offset(cx, cy + u * 0.02);
    canvas.drawCircle(center, u * 0.22, matchaOuter);
    canvas.drawCircle(center, u * 0.175, cream);
    canvas.drawCircle(center, u * 0.135, matchaLight);
    canvas.drawCircle(center, u * 0.09, cream);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: u * 0.115),
      0.2,
      4.4,
      false,
      spiral,
    );
    canvas.drawCircle(center, u * 0.028, Paint()..color = const Color(0xFF8C3B3B));
  }

  @override
  bool shouldRepaint(covariant _BakeryArtPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
