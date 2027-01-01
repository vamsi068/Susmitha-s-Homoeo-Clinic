import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import 'clinic_image.dart';
import 'clinic_logo.dart';
import 'clinic_shell.dart';

/// Maps icon keys stored in Supabase to Material Icons.
IconData clinicIconFromKey(String key) {
  switch (key) {
    case 'shield_leaf':
      return Icons.eco_outlined;
    case 'heart':
      return Icons.favorite_border_rounded;
    case 'shield_check':
      return Icons.verified_user_outlined;
    case 'stethoscope':
      return Icons.medical_services_outlined;
    case 'lotus':
      return Icons.spa_outlined;
    case 'people':
      return Icons.groups_outlined;
    case 'leaf':
      return Icons.energy_savings_leaf_outlined;
    case 'video':
      return Icons.videocam_outlined;
    case 'check_circle':
      return Icons.check_circle_outline_rounded;
    case 'target':
      return Icons.track_changes_rounded;
    case 'person':
      return Icons.person_outline_rounded;
    case 'clock':
      return Icons.access_time_rounded;
    case 'phone':
      return Icons.phone_android_rounded;
    case 'chat':
      return Icons.chat_bubble_outline_rounded;
    case 'graduation':
      return Icons.school_outlined;
    case 'lungs':
      return Icons.air_rounded;
    case 'skin':
      return Icons.pan_tool_alt_outlined;
    case 'digestive':
      return Icons.spa_outlined;
    case 'joint':
      return Icons.accessibility_new_rounded;
    case 'children':
      return Icons.child_care_rounded;
    case 'thyroid':
      return Icons.bloodtype_outlined;
    case 'women':
      return Icons.female_rounded;
    case 'other':
    default:
      return Icons.health_and_safety_outlined;
  }
}

/// Centered max-width container used across all sections.
class PageContentContainer extends StatelessWidget {
  const PageContentContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: ClinicTheme.maxContentWidth),
          child: child,
        ),
      ),
    );
  }
}

/// Soft mint hero backdrop with organic wave shapes & subtle decorative dot grid.
class HeroMintBackground extends StatelessWidget {
  const HeroMintBackground({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 34),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFEAF6F3),
            Color(0xFFF6FCFA),
            Color(0xFFE8F5F1),
          ],
        ),
      ),
      child: CustomPaint(
        painter: _MintWaveBackgroundPainter(),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _MintWaveBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Organic translucent teal wave on right side
    final rightWave = Paint()
      ..color = const Color(0xFF9CD7CC).withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    final path1 = Path()
      ..moveTo(size.width * 0.78, 0)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.35,
        size.width * 0.84,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.94,
        size.height * 0.80,
        size.width * 0.76,
        size.height,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path1, rightWave);

    // Secondary soft mint bubble lower-right
    final bubblePaint = Paint()
      ..color = const Color(0xFF7ECAC0).withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.76),
      size.height * 0.34,
      bubblePaint,
    );

    // Subtle decorative dot grid near center
    final dotPaint = Paint()
      ..color = ClinicColors.primaryTeal.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    final startX = size.width * 0.48;
    final startY = size.height * 0.22;
    for (var row = 0; row < 5; row++) {
      for (var col = 0; col < 5; col++) {
        canvas.drawCircle(
          Offset(startX + col * 11, startY + row * 11),
          1.4,
          dotPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Soft mint pill badge with small lotus icon at top of hero sections.
class HeroBadgePill extends StatelessWidget {
  const HeroBadgePill({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFDDF1EC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC4E5DD)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SmallLotusIcon(size: 14, color: ClinicColors.primaryTeal),
          const SizedBox(width: 7),
          Text(
            text.toUpperCase(),
            style: ClinicTheme.body(
              size: 11,
              weight: FontWeight.w700,
              color: ClinicColors.primaryTeal,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact mini trust badge (icon + title + subtitle) used under hero buttons.
class MiniFeatureItem extends StatelessWidget {
  const MiniFeatureItem({
    super.key,
    required this.iconKey,
    required this.title,
    required this.subtitle,
  });

  final String iconKey;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: ClinicColors.pureWhite,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFCDE7E1)),
          ),
          child: Icon(
            clinicIconFromKey(iconKey),
            size: 16,
            color: ClinicColors.primaryTeal,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: ClinicTheme.body(
                size: 12.2,
                weight: FontWeight.w700,
                color: ClinicColors.textDark,
                height: 1.2,
              ),
            ),
            Text(
              subtitle,
              style: ClinicTheme.body(
                size: 10.8,
                color: ClinicColors.textMuted,
                height: 1.25,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Circular framed doctor portrait with floating identity, badge, and timings cards.
/// Matches Home (Image 3) and About Doctor (Image 5).
class DoctorHeroPortraitCluster extends StatelessWidget {
  const DoctorHeroPortraitCluster({
    super.key,
    required this.doctor,
    required this.settings,
  });

  final DoctorProfile doctor;
  final ClinicSettings settings;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 470,
      height: 390,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Outer soft mint halo circle
          Positioned(
            top: 8,
            child: Container(
              width: 344,
              height: 344,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD5EFE9).withValues(alpha: 0.65),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 3,
                ),
              ),
              padding: const EdgeInsets.all(10),
              child: ClipOval(
                child: ClinicImage(
                  source: doctor.portraitUrl,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
          ),

          // Floating Top-Right Badge ("We treat all acute & chronic complaints ✓")
          Positioned(
            top: 86,
            right: 4,
            child: Container(
              width: 112,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                boxShadow: ClinicTheme.cardShadow,
                border: Border.all(color: ClinicColors.borderLight),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SmallLotusIcon(
                    size: 26,
                    color: Color(0xFF5FC3B6),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    doctor.badgeText,
                    textAlign: TextAlign.center,
                    style: ClinicTheme.body(
                      size: 10.5,
                      weight: FontWeight.w600,
                      color: ClinicColors.textDark,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: ClinicColors.primaryTeal,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating Bottom-Left Doctor Identity Card
          Positioned(
            left: 0,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.97),
                borderRadius: BorderRadius.circular(16),
                boxShadow: ClinicTheme.cardShadow,
                border: Border.all(color: ClinicColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LotusCaduceusMark(size: 40),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        doctor.fullName,
                        style: ClinicTheme.serifDisplay(
                          size: 16.5,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doctor.qualifications,
                        style: ClinicTheme.body(
                          size: 11.2,
                          weight: FontWeight.w600,
                          color: ClinicColors.textBody,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: ClinicColors.primaryTeal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          doctor.roleTitle,
                          style: ClinicTheme.body(
                            size: 10,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Floating Bottom-Right Timings Card
          Positioned(
            right: 4,
            bottom: 18,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                boxShadow: ClinicTheme.cardShadow,
                border: Border.all(color: ClinicColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: ClinicColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Timings',
                        style: ClinicTheme.body(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                      Text(
                        settings.daysShort,
                        style: ClinicTheme.body(
                          size: 10.2,
                          weight: FontWeight.w600,
                          color: ClinicColors.textDark,
                        ),
                      ),
                      Text(
                        '${settings.morningHours}\n${settings.eveningHours}',
                        style: ClinicTheme.body(
                          size: 9.8,
                          color: ClinicColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width teal horizontal trust bar shown below Hero on Home & Treatments.
class TealTrustStrip extends StatelessWidget {
  const TealTrustStrip({super.key, required this.items});

  final List<SiteHighlight> items;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [ClinicColors.trustStripLeft, ClinicColors.trustStripRight],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: PageContentContainer(
        child: isWide
            ? Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    Expanded(child: _TrustStripCell(item: items[i])),
                    if (i < items.length - 1)
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.white.withValues(alpha: 0.30),
                      ),
                  ],
                ],
              )
            : Wrap(
                spacing: 24,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  for (final item in items)
                    SizedBox(width: 210, child: _TrustStripCell(item: item)),
                ],
              ),
      ),
    );
  }
}

class _TrustStripCell extends StatelessWidget {
  const _TrustStripCell({required this.item});

  final SiteHighlight item;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.iconKey == 'lotus')
          const SmallLotusIcon(size: 24, color: Colors.white)
        else
          Icon(
            clinicIconFromKey(item.iconKey),
            color: Colors.white,
            size: 24,
          ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.title,
                style: ClinicTheme.body(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              Text(
                item.subtitle,
                style: ClinicTheme.body(
                  size: 11.4,
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Centered section heading with flanked eyebrow rules ("— OUR TREATMENTS —").
class SectionTitleBlock extends StatelessWidget {
  const SectionTitleBlock({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 1,
              color: const Color(0xFFB7DDD5),
            ),
            const SizedBox(width: 10),
            Text(
              eyebrow.toUpperCase(),
              style: ClinicTheme.body(
                size: 11.5,
                weight: FontWeight.w700,
                color: ClinicColors.primaryTeal,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 34,
              height: 1,
              color: const Color(0xFFB7DDD5),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: ClinicTheme.serifDisplay(
            size: 32,
            weight: FontWeight.w700,
            color: ClinicColors.deepTealHeading,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: ClinicTheme.body(
                size: 13.8,
                color: ClinicColors.textBody,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Individual Treatment Category Card matching the 4x2 grid on Home & Treatments.
class TreatmentConditionCard extends StatefulWidget {
  const TreatmentConditionCard({
    super.key,
    required this.treatment,
    required this.useDetailedList,
    required this.onLearnMore,
  });

  final TreatmentItem treatment;
  final bool useDetailedList;
  final VoidCallback onLearnMore;

  @override
  State<TreatmentConditionCard> createState() => _TreatmentConditionCardState();
}

class _TreatmentConditionCardState extends State<TreatmentConditionCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.treatment;
    final conditions =
        widget.useDetailedList ? t.detailedConditions : t.homeConditions;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onLearnMore,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ClinicColors.pureWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovering
                  ? ClinicColors.primaryTeal.withValues(alpha: 0.45)
                  : ClinicColors.borderLight,
            ),
            boxShadow: _hovering
                ? ClinicTheme.cardShadow
                : ClinicTheme.subtleShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left column: icon + title + bullet list + Learn More
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: t.iconBgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            clinicIconFromKey(t.iconKey),
                            size: 18,
                            color: t.iconColor,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            t.title,
                            style: ClinicTheme.body(
                              size: 13.8,
                              weight: FontWeight.w700,
                              color: ClinicColors.deepTealHeading,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 3.5,
                        children: [
                          for (final cond in conditions)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 4,
                                  height: 4,
                                  margin: const EdgeInsets.only(right: 5),
                                  decoration: const BoxDecoration(
                                    color: ClinicColors.primaryTeal,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    cond,
                                    style: ClinicTheme.body(
                                      size: 11.2,
                                      color: ClinicColors.textDark,
                                      height: 1.32,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Learn More',
                          style: ClinicTheme.body(
                            size: 11.8,
                            weight: FontWeight.w700,
                            color: ClinicColors.primaryTeal,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: ClinicColors.primaryTeal,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Right visual illustration / photo
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ClinicImage(
                    source: t.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Interactive dialog showing full details of a treatment category + Book button.
void showTreatmentDetailDialog(
  BuildContext context, {
  required TreatmentItem treatment,
  required ClinicSettings settings,
  required void Function(String problem) onBookWithProblem,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: ClinicColors.pureWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: treatment.iconBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      clinicIconFromKey(treatment.iconKey),
                      color: treatment.iconColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      treatment.title,
                      style: ClinicTheme.serifDisplay(
                        size: 24,
                        color: ClinicColors.deepTealHeading,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: ClinicImage(
                    source: treatment.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                treatment.description,
                style: ClinicTheme.body(size: 13.8, color: ClinicColors.textBody),
              ),
              const SizedBox(height: 14),
              Text(
                'Conditions Treated:',
                style: ClinicTheme.body(
                  size: 13,
                  weight: FontWeight.w700,
                  color: ClinicColors.deepTealHeading,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final cond in treatment.detailedConditions)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: ClinicColors.softMintBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        cond,
                        style: ClinicTheme.body(
                          size: 12,
                          weight: FontWeight.w600,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ClinicColors.primaryTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: const Icon(Icons.calendar_month_outlined, size: 18),
                      label: const Text('Book Appointment'),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onBookWithProblem(treatment.title);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ClinicColors.primaryTeal,
                      side: const BorderSide(color: ClinicColors.primaryTeal),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    icon: const Icon(Icons.chat_rounded, size: 17),
                    label: const Text('WhatsApp'),
                    onPressed: () => ClinicActions.openWhatsApp(
                      settings.whatsappNumber,
                      message:
                          'Hello Dr. Susmitha, I would like to enquire about ${treatment.title}.',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shared "Why Homoeopathy? / Healing That Goes Deeper" card (Home & Treatments).
class WhyHomoeopathyFeatureCard extends StatelessWidget {
  const WhyHomoeopathyFeatureCard({
    super.key,
    required this.eyebrow,
    required this.heading,
    required this.description,
    required this.imageUrl,
    required this.points,
    this.onKnowMore,
  });

  final String eyebrow;
  final String heading;
  final String description;
  final String imageUrl;
  final List<SiteHighlight> points;
  final VoidCallback? onKnowMore;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5F2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.borderLight),
      ),
      clipBehavior: Clip.antiAlias,
      child: isWide
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 42,
                    child: ClinicImage(source: imageUrl, fit: BoxFit.cover),
                  ),
                  Expanded(
                    flex: 58,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: _content(),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 200,
                  child: ClinicImage(source: imageUrl, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: _content(),
                ),
              ],
            ),
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: ClinicTheme.body(
            size: 11,
            weight: FontWeight.w700,
            color: ClinicColors.primaryTeal,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          heading,
          style: ClinicTheme.serifDisplay(
            size: 25,
            color: ClinicColors.deepTealHeading,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: ClinicTheme.body(size: 13.2, color: ClinicColors.textBody),
        ),
        const SizedBox(height: 16),
        _pointsGrid(points),
        if (onKnowMore != null) ...[
          const SizedBox(height: 16),
          InkWell(
            onTap: onKnowMore,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Know More About Homoeopathy',
                  style: ClinicTheme.body(
                    size: 12.8,
                    weight: FontWeight.w700,
                    color: ClinicColors.primaryTeal,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: ClinicColors.primaryTeal,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _pointsGrid(List<SiteHighlight> items) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final first = items[i];
      final second = i + 1 < items.length ? items[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + 2 < items.length ? 12 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _pointTile(first)),
              const SizedBox(width: 14),
              Expanded(
                child: second != null ? _pointTile(second) : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _pointTile(SiteHighlight point) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: ClinicColors.primaryTeal,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                point.title,
                style: ClinicTheme.body(
                  size: 12.8,
                  weight: FontWeight.w700,
                  color: ClinicColors.textDark,
                  height: 1.2,
                ),
              ),
              Text(
                point.subtitle,
                style: ClinicTheme.body(
                  size: 11.4,
                  color: ClinicColors.textMuted,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class BookAppointmentTealCard extends StatelessWidget {
  const BookAppointmentTealCard({
    super.key,
    required this.settings,
    this.showPrivacyNote = false,
    this.bottomImageUrl,
  });

  final ClinicSettings settings;
  final bool showPrivacyNote;
  final String? bottomImageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF15857A), Color(0xFF28A497)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: ClinicTheme.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.calendar_month_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Book an Appointment',
                            style: ClinicTheme.serifDisplay(
                              size: 21,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            'Visit us in clinic or consult online.',
                            style: ClinicTheme.body(
                              size: 12,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _tealInfoRow(
                  Icons.access_time_rounded,
                  'Clinic Timings',
                  '${settings.daysOpen}\nMorning: ${settings.morningHours}\nEvening: ${settings.eveningHours}',
                ),
                const SizedBox(height: 12),
                _tealInfoRow(
                  Icons.videocam_outlined,
                  'Online Consultation Available',
                  'Connect from anywhere',
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(
                        Icons.chat_rounded,
                        color: Color(0xFFA9F0E4),
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Call / WhatsApp',
                          style: ClinicTheme.body(
                            size: 11.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        Text(
                          settings.phone,
                          style: ClinicTheme.body(
                            size: 20,
                            weight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: ClinicColors.deepTealHeading,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () =>
                        ClinicActions.openWhatsApp(settings.whatsappNumber),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.chat_rounded,
                          size: 17,
                          color: ClinicColors.whatsappGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Chat on WhatsApp',
                          style: ClinicTheme.body(
                            size: 13.5,
                            weight: FontWeight.w700,
                            color: ClinicColors.deepTealHeading,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 15),
                      ],
                    ),
                  ),
                ),
                if (showPrivacyNote) ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Your details are safe & private.',
                          style: ClinicTheme.body(
                            size: 11.4,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (bottomImageUrl != null && bottomImageUrl!.isNotEmpty)
            SizedBox(
              height: 86,
              width: double.infinity,
              child: ClinicImage(
                source: bottomImageUrl!,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }

  Widget _tealInfoRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, color: const Color(0xFFA9F0E4), size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ClinicTheme.body(
                  size: 12.6,
                  weight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              Text(
                subtitle,
                style: ClinicTheme.body(
                  size: 11.6,
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.38,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Primary solid WhatsApp CTA pill button ("Book on WhatsApp 9493660325").
class WhatsAppBookButton extends StatelessWidget {
  const WhatsAppBookButton({
    super.key,
    required this.phone,
    required this.onPressed,
  });

  final String phone;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ClinicColors.primaryTeal, ClinicColors.primaryTealLight],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: ClinicColors.primaryTeal.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chat_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Book on WhatsApp',
                      style: ClinicTheme.body(
                        size: 12.8,
                        weight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      phone,
                      style: ClinicTheme.body(
                        size: 11.4,
                        weight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.92),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Outlined pill button ("Online Consultation Available →").
class OnlineConsultOutlineButton extends StatelessWidget {
  const OnlineConsultOutlineButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: ClinicColors.pureWhite,
        foregroundColor: ClinicColors.deepTealHeading,
        side: const BorderSide(color: Color(0xFFB7DAD3), width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_rounded,
            size: 18,
            color: ClinicColors.primaryTeal,
          ),
          const SizedBox(width: 8),
          Text(
            'Online Consultation Available',
            style: ClinicTheme.body(
              size: 13,
              weight: FontWeight.w600,
              color: ClinicColors.deepTealHeading,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward_rounded, size: 15),
        ],
      ),
    );
  }
}
