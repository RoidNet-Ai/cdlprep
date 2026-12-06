import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// A lane: dark asphalt strip with white edge lines and a dashed yellow
/// centre line that extends with [value] (0..1).
class LaneDashBar extends StatelessWidget {
  const LaneDashBar({super.key, required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      value: '${(value * 100).round()}%',
      child: SizedBox(
        height: 16,
        width: double.infinity,
        child: CustomPaint(painter: _LanePainter(value.clamp(0.0, 1.0))),
      ),
    );
  }
}

class _LanePainter extends CustomPainter {
  const _LanePainter(this.value);
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    canvas.drawRRect(track, Paint()..color = AppColors.asphaltDeep);
    // Edge lines.
    final edge = Paint()
      ..color = AppColors.roadLine.withValues(alpha: 0.55)
      ..strokeWidth = 1.4;
    canvas.drawLine(Offset(6, 2.5), Offset(size.width - 6, 2.5), edge);
    canvas.drawLine(
      Offset(6, size.height - 2.5),
      Offset(size.width - 6, size.height - 2.5),
      edge,
    );
    // Dashed centre line up to [value].
    if (value <= 0) return;
    final dash = Paint()
      ..color = AppColors.seed
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const dashLen = 14.0, gap = 10.0;
    final y = size.height / 2;
    final end = size.width * value;
    for (var x = 6.0; x < end - 4; x += dashLen + gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(min(x + dashLen, end - 4), y),
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(_LanePainter old) => old.value != value;
}

/// Pass-readiness gauge: a semicircular dial (0-100%) in road-sign yellow
/// with a needle, drawn on asphalt.
class ReadinessGauge extends StatelessWidget {
  const ReadinessGauge({
    super.key,
    required this.value,
    required this.centerLabel,
    this.size = 132,
  });
  final double value; // 0..1
  final String centerLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.62,
      child: CustomPaint(
        painter: _GaugePainter(
          value: value.clamp(0.0, 1.0),
          label: centerLabel,
          labelStyle: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontFamily: 'BarlowCondensed',
            fontFamilyFallback: const ['Barlow', 'Almarai'],
            fontWeight: FontWeight.w700,
            color: AppColors.roadLine,
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.value,
    required this.label,
    required this.labelStyle,
  });
  final double value;
  final String label;
  final TextStyle? labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 4);
    final radius = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);
    // Track arc.
    canvas.drawArc(
      rect,
      pi,
      pi,
      false,
      Paint()
        ..color = AppColors.roadPaint.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    // Value arc.
    if (value > 0) {
      canvas.drawArc(
        rect,
        pi,
        pi * value,
        false,
        Paint()
          ..color = AppColors.seed
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );
    }
    // Needle.
    final angle = pi + pi * value;
    final tip = center + Offset(cos(angle), sin(angle)) * (radius - 18);
    canvas.drawLine(
      center,
      tip,
      Paint()
        ..color = AppColors.roadLine
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 5, Paint()..color = AppColors.roadLine);
    // Percentage under the needle pivot.
    final tp = TextPainter(
      text: TextSpan(text: label, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    tp.paint(
      canvas,
      center - Offset(tp.width / 2, tp.height + 14),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value || old.label != label;
}

/// Pentagon route-marker shape (point at the bottom), used for the
/// endorsement tiles: yellow border on asphalt, like a road sign.
class SignShape extends StatelessWidget {
  const SignShape({
    super.key,
    required this.child,
    this.borderColor = AppColors.seed,
    this.fillColor = AppColors.asphalt,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 18),
  });
  final Widget child;
  final Color borderColor;
  final Color fillColor;
  final EdgeInsets padding;

  static Path pathFor(Size size) {
    final w = size.width, h = size.height;
    return Path()
      ..moveTo(6, 0)
      ..lineTo(w - 6, 0)
      ..quadraticBezierTo(w, 0, w, 6)
      ..lineTo(w, h * 0.62)
      ..quadraticBezierTo(w, h * 0.68, w - 6, h * 0.72)
      ..lineTo(w / 2 + 14, h - 8)
      ..quadraticBezierTo(w / 2, h, w / 2 - 14, h - 8)
      ..lineTo(6, h * 0.72)
      ..quadraticBezierTo(0, h * 0.68, 0, h * 0.62)
      ..lineTo(0, 6)
      ..quadraticBezierTo(0, 0, 6, 0)
      ..close();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SignPainter(border: borderColor, fill: fillColor),
      child: ClipPath(
        clipper: _SignClipper(),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _SignClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => SignShape.pathFor(size);
  @override
  bool shouldReclip(_SignClipper old) => false;
}

class _SignPainter extends CustomPainter {
  const _SignPainter({required this.border, required this.fill});
  final Color border;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final path = SignShape.pathFor(size);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.border != border || old.fill != fill;
}
