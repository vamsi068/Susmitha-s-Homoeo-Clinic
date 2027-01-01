import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/clinic_theme.dart';

/// Custom vector Lotus + Caduceus emblem matching Susmitha's Homoeo Clinic brand.
class LotusCaduceusMark extends StatelessWidget {
  const LotusCaduceusMark({
    super.key,
    this.size = 44,
    this.lightVariant = false,
  });

  final double size;
  final bool lightVariant;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LotusCaduceusPainter(lightVariant: lightVariant),
    );
  }
}

class _LotusCaduceusPainter extends CustomPainter {
  const _LotusCaduceusPainter({required this.lightVariant});

  final bool lightVariant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Outer petals (soft aqua / light teal)
    final outerPetalPaint = Paint()
      ..color = lightVariant
          ? const Color(0xFF7BE0D2).withValues(alpha: 0.72)
          : const Color(0xFF83D5CA).withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    // Inner petals (primary teal)
    final innerPetalPaint = Paint()
      ..color = lightVariant
          ? const Color(0xFF47C4B5)
          : const Color(0xFF289F92)
      ..style = PaintingStyle.fill;

    // Center tall petal
    final centerPetalPaint = Paint()
      ..color = lightVariant
          ? const Color(0xFFA7EFE4)
          : const Color(0xFF55BEB1)
      ..style = PaintingStyle.fill;

    // Left outer petal
    final leftOuter = Path()
      ..moveTo(cx, h * 0.66)
      ..quadraticBezierTo(w * 0.14, h * 0.62, w * 0.08, h * 0.34)
      ..quadraticBezierTo(w * 0.32, h * 0.36, cx, h * 0.62)
      ..close();
    canvas.drawPath(leftOuter, outerPetalPaint);

    // Right outer petal
    final rightOuter = Path()
      ..moveTo(cx, h * 0.66)
      ..quadraticBezierTo(w * 0.86, h * 0.62, w * 0.92, h * 0.34)
      ..quadraticBezierTo(w * 0.68, h * 0.36, cx, h * 0.62)
      ..close();
    canvas.drawPath(rightOuter, outerPetalPaint);

    // Left mid petal
    final leftMid = Path()
      ..moveTo(cx, h * 0.65)
      ..quadraticBezierTo(w * 0.22, h * 0.45, w * 0.26, h * 0.18)
      ..quadraticBezierTo(w * 0.44, h * 0.28, cx, h * 0.60)
      ..close();
    canvas.drawPath(leftMid, innerPetalPaint);

    // Right mid petal
    final rightMid = Path()
      ..moveTo(cx, h * 0.65)
      ..quadraticBezierTo(w * 0.78, h * 0.45, w * 0.74, h * 0.18)
      ..quadraticBezierTo(w * 0.56, h * 0.28, cx, h * 0.60)
      ..close();
    canvas.drawPath(rightMid, innerPetalPaint);

    // Center lotus petal
    final centerPetal = Path()
      ..moveTo(cx, h * 0.64)
      ..quadraticBezierTo(w * 0.34, h * 0.35, cx, h * 0.08)
      ..quadraticBezierTo(w * 0.66, h * 0.35, cx, h * 0.64)
      ..close();
    canvas.drawPath(centerPetal, centerPetalPaint);

    // Golden caduceus staff + stylized wings
    final goldPaint = Paint()
      ..color = lightVariant ? const Color(0xFFE9C97B) : ClinicColors.goldAccent
      ..strokeWidth = (w * 0.048).clamp(1.2, 2.5)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final goldFill = Paint()
      ..color = lightVariant ? const Color(0xFFE9C97B) : ClinicColors.goldAccent
      ..style = PaintingStyle.fill;

    // Staff vertical line
    canvas.drawLine(
      Offset(cx, h * 0.40),
      Offset(cx, h * 0.92),
      goldPaint,
    );

    // Top orb on staff
    canvas.drawCircle(Offset(cx, h * 0.38), w * 0.055, goldFill);

    // Intertwining serpents (subtle S curves)
    final serpent1 = Path()
      ..moveTo(cx - w * 0.12, h * 0.48)
      ..quadraticBezierTo(cx + w * 0.14, h * 0.58, cx - w * 0.10, h * 0.68)
      ..quadraticBezierTo(cx + w * 0.10, h * 0.78, cx, h * 0.88);
    canvas.drawPath(serpent1, goldPaint);

    final serpent2 = Path()
      ..moveTo(cx + w * 0.12, h * 0.48)
      ..quadraticBezierTo(cx - w * 0.14, h * 0.58, cx + w * 0.10, h * 0.68)
      ..quadraticBezierTo(cx - w * 0.10, h * 0.78, cx, h * 0.88);
    canvas.drawPath(serpent2, goldPaint);
  }

  @override
  bool shouldRepaint(covariant _LotusCaduceusPainter oldDelegate) =>
      oldDelegate.lightVariant != lightVariant;
}

/// Small simple lotus icon used inside pills, badges, and footer credit.
class SmallLotusIcon extends StatelessWidget {
  const SmallLotusIcon({
    super.key,
    this.size = 16,
    this.color = ClinicColors.primaryTeal,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.78),
      painter: _SmallLotusPainter(color: color),
    );
  }
}

class _SmallLotusPainter extends CustomPainter {
  const _SmallLotusPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final basePaint = Paint()..color = color;
    final sidePaint = Paint()..color = color.withValues(alpha: 0.68);

    final center = Path()
      ..moveTo(cx, h * 0.92)
      ..quadraticBezierTo(w * 0.28, h * 0.48, cx, h * 0.04)
      ..quadraticBezierTo(w * 0.72, h * 0.48, cx, h * 0.92)
      ..close();

    final left = Path()
      ..moveTo(cx, h * 0.92)
      ..quadraticBezierTo(w * 0.12, h * 0.85, w * 0.04, h * 0.36)
      ..quadraticBezierTo(w * 0.34, h * 0.44, cx, h * 0.88)
      ..close();

    final right = Path()
      ..moveTo(cx, h * 0.92)
      ..quadraticBezierTo(w * 0.88, h * 0.85, w * 0.96, h * 0.36)
      ..quadraticBezierTo(w * 0.66, h * 0.44, cx, h * 0.88)
      ..close();

    canvas.drawPath(left, sidePaint);
    canvas.drawPath(right, sidePaint);
    canvas.drawPath(center, basePaint);
  }

  @override
  bool shouldRepaint(covariant _SmallLotusPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Complete Susmitha's Homoeo Clinic brand lockup used in Header and Footer.
class ClinicBrandLogo extends StatelessWidget {
  const ClinicBrandLogo({
    super.key,
    required this.line1,
    required this.line2,
    this.tagline,
    this.darkMode = false,
    this.compact = false,
  });

  final String line1;
  final String line2;
  final String? tagline;
  final bool darkMode;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final markSize = compact ? 38.0 : 48.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        LotusCaduceusMark(size: markSize, lightVariant: darkMode),
        SizedBox(width: compact ? 8 : 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              line1,
              style: GoogleFonts.playfairDisplay(
                fontSize: compact ? 18 : 22,
                fontWeight: FontWeight.w700,
                color: darkMode
                    ? ClinicColors.pureWhite
                    : ClinicColors.deepTealHeading,
                height: 1.0,
              ),
            ),
            Text(
              line2,
              style: GoogleFonts.playfairDisplay(
                fontSize: compact ? 14.5 : 17.5,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                color: darkMode
                    ? const Color(0xFFD6F2ED)
                    : ClinicColors.primaryTeal,
                height: 1.08,
              ),
            ),
            if (tagline != null && tagline!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                tagline!,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: compact ? 8.5 : 9.5,
                  fontWeight: FontWeight.w500,
                  color: darkMode
                      ? Colors.white.withValues(alpha: 0.78)
                      : ClinicColors.textMuted,
                  letterSpacing: 0.25,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
