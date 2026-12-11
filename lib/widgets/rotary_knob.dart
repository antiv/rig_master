import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Vizuelni kružni potenciometar (0.0 – 10.0) u stilu pravog pojačala/pedale.
class RotaryKnob extends StatelessWidget {
  const RotaryKnob({
    super.key,
    required this.label,
    required this.value,
    this.accentColor = RigColors.amber,
    this.size = 68,
    this.dimmed = false,
  });

  final String label;
  final double value;
  final Color accentColor;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 10.0);
    final valueText = clamped == clamped.roundToDouble()
        ? clamped.toInt().toString()
        : clamped.toStringAsFixed(1);

    return Opacity(
      opacity: dimmed ? 0.45 : 1.0,
      child: SizedBox(
        width: size + (size <= 54 ? 12 : 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _RotaryKnobPainter(
                  value: clamped,
                  accentColor: accentColor,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      valueText,
                      style: TextStyle(
                        fontSize: size * 0.22,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: size <= 54 ? 3 : 5),
            Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: size <= 54 ? 9.5 : 10.5,
                fontWeight: FontWeight.w700,
                color: RigColors.textSecondary,
                letterSpacing: 0.3,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RotaryKnobPainter extends CustomPainter {
  _RotaryKnobPainter({
    required this.value,
    required this.accentColor,
  });

  final double value;
  final Color accentColor;

  // Početak na 135 stepeni (dole-levo, 7:30h), raspon 270 stepeni (do 4:30h).
  static const double _startAngle = 135 * math.pi / 180;
  static const double _sweepRange = 270 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 4;
    final knobRadius = outerRadius - 7;
    final normalized = (value / 10.0).clamp(0.0, 1.0);
    final currentAngle = _startAngle + normalized * _sweepRange;

    // 1. Pozadinski luk skale
    final bgArcPaint = Paint()
      ..color = RigColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      _startAngle,
      _sweepRange,
      false,
      bgArcPaint,
    );

    // 2. Aktivni svetleći luk
    if (normalized > 0) {
      final activeArcPaint = Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius),
        _startAngle,
        normalized * _sweepRange,
        false,
        activeArcPaint,
      );
    }

    // 3. Crtice podeoka (0 do 10)
    final tickPaint = Paint()
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i <= 10; i++) {
      final tickFrac = i / 10.0;
      final angle = _startAngle + tickFrac * _sweepRange;
      final isPassed = tickFrac <= normalized + 0.01;
      tickPaint.color =
          isPassed ? accentColor.withValues(alpha: 0.9) : RigColors.border;

      final p1 = Offset(
        center.dx + (outerRadius + 2.5) * math.cos(angle),
        center.dy + (outerRadius + 2.5) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (outerRadius + 4.8) * math.cos(angle),
        center.dy + (outerRadius + 4.8) * math.sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // 4. Telo potenciometra (metalni gradijent)
    final bodyRect = Rect.fromCircle(center: center, radius: knobRadius);
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF2D3344),
          Color(0xFF171A24),
        ],
      ).createShader(bodyRect);

    canvas.drawCircle(center, knobRadius, bodyPaint);

    // Ivica potenciometra
    final rimPaint = Paint()
      ..color = const Color(0xFF3E465E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, knobRadius, rimPaint);

    // 5. Kazaljka (marker linija) na kapici potenciometra
    final pointerInner = knobRadius * 0.48;
    final pointerOuter = knobRadius - 2.5;
    final pointerStart = Offset(
      center.dx + pointerInner * math.cos(currentAngle),
      center.dy + pointerInner * math.sin(currentAngle),
    );
    final pointerEnd = Offset(
      center.dx + pointerOuter * math.cos(currentAngle),
      center.dy + pointerOuter * math.sin(currentAngle),
    );

    final pointerPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(pointerStart, pointerEnd, pointerPaint);
  }

  @override
  bool shouldRepaint(covariant _RotaryKnobPainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.accentColor != accentColor;
  }
}

/// Prikaz preklopnika / selektora (npr. 5-polni magnet na gitari ili Kanal na pojačalu).
class ControlSelectorBadge extends StatelessWidget {
  const ControlSelectorBadge({
    super.key,
    required this.label,
    required this.selectedValue,
    this.accentColor = RigColors.amber,
    this.compact = false,
  });

  final String label;
  final String selectedValue;
  final Color accentColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width - 64;
    if (compact) {
      return Container(
        constraints: BoxConstraints(maxWidth: maxWidth > 120 ? maxWidth : 120),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: RigColors.bgPrimary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accentColor.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${label.toUpperCase()}: ',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: RigColors.textMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                    TextSpan(
                      text: selectedValue,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth > 120 ? maxWidth : 120),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: RigColors.bgPrimary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: RigColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  selectedValue,
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: RigColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
