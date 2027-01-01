import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_image.dart';
import '../widgets/clinic_logo.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Pin-to-pin Clinic Timings Page matching the uploaded Timings mockup,
/// driven dynamically from Supabase `clinic_settings`, `clinic_timings`,
/// `doctor_profile`, and `page_contents`.
class TimingsPage extends StatelessWidget {
  const TimingsPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  List<String> _extraStringList(
    PageContent page,
    String key,
    List<String> fallback,
  ) {
    final raw = page.extra[key];
    if (raw is List && raw.isNotEmpty) {
      return raw.map((e) => e.toString()).toList();
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final page = data.page('timings');
    final settings = data.settings;
    final doctor = data.doctor;
    final timings = data.timings;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 980;

    final morningFeatures = _extraStringList(page, 'morning_features', const [
      'In-Clinic Consultation',
      'Follow-up Visits',
      'All Age Groups Welcome',
    ]);
    final eveningFeatures = _extraStringList(page, 'evening_features', const [
      'In-Clinic Consultation',
      'Online Consultation',
      'Follow-up & New Patients',
    ]);
    final sundayFeatures = _extraStringList(page, 'sunday_features', const [
      'Clinic Closed',
      'Online Consultation Not Available',
      'For emergencies, please call or WhatsApp',
    ]);
    final onlinePoints = _extraStringList(page, 'online_banner_points', const [
      'Video / Phone Consultation',
      'Easy Prescription & Follow-up',
      'For All Age Groups',
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. HERO SECTION (matches Timings mockup top band)
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 30 : 22),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 52,
                        child: _heroLeft(page),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 48,
                        child: Center(
                          child: _TimingsDoctorPortraitCluster(doctor: doctor),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heroLeft(page),
                      const SizedBox(height: 24),
                      Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _TimingsDoctorPortraitCluster(doctor: doctor),
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        // 2. PLAN YOUR VISIT — OUR CLINIC TIMINGS
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 38),
          child: PageContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitleBlock(
                  eyebrow: page.extraText('section_eyebrow', 'PLAN YOUR VISIT'),
                  title:
                      page.extraText('section_heading', 'Our Clinic Timings'),
                  subtitle: page.extraText(
                    'section_subheading',
                    'We offer convenient morning and evening sessions from Monday to Saturday.\nSundays we remain closed so we can continue learning and caring better.',
                  ),
                ),
                const SizedBox(height: 26),

                // 3 SESSION CARDS (Morning / Evening Featured Teal / Sunday Closed)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    if (maxW >= 860) {
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _SessionCard(
                                variant: _SessionVariant.morning,
                                badgeLabel: 'MORNING SESSION',
                                timeHeading: settings.morningHours,
                                subLabel: 'Monday to Saturday',
                                features: morningFeatures,
                                footerText: settings.daysOpen,
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: _SessionCard(
                                variant: _SessionVariant.evening,
                                badgeLabel: 'EVENING SESSION',
                                timeHeading: settings.eveningHours,
                                subLabel: 'Monday to Saturday',
                                features: eveningFeatures,
                                footerText: settings.daysOpen,
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: _SessionCard(
                                variant: _SessionVariant.sunday,
                                badgeLabel: 'SUNDAY',
                                timeHeading: 'Closed',
                                subLabel: 'No Clinic Services',
                                features: sundayFeatures,
                                footerText: 'Every Sunday',
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: [
                        _SessionCard(
                          variant: _SessionVariant.morning,
                          badgeLabel: 'MORNING SESSION',
                          timeHeading: settings.morningHours,
                          subLabel: 'Monday to Saturday',
                          features: morningFeatures,
                          footerText: settings.daysOpen,
                        ),
                        const SizedBox(height: 16),
                        _SessionCard(
                          variant: _SessionVariant.evening,
                          badgeLabel: 'EVENING SESSION',
                          timeHeading: settings.eveningHours,
                          subLabel: 'Monday to Saturday',
                          features: eveningFeatures,
                          footerText: settings.daysOpen,
                        ),
                        const SizedBox(height: 16),
                        _SessionCard(
                          variant: _SessionVariant.sunday,
                          badgeLabel: 'SUNDAY',
                          timeHeading: 'Closed',
                          subLabel: 'No Clinic Services',
                          features: sundayFeatures,
                          footerText: 'Every Sunday',
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // 3. BOTTOM TWO-COLUMN SPLIT (Weekly Schedule + Online Banner | Book Appointment Card)
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 68,
                        child: Column(
                          children: [
                            _WeeklyScheduleGlanceCard(
                              settings: settings,
                              timings: timings,
                            ),
                            const SizedBox(height: 18),
                            _OnlineConsultationBanner(
                              title: page.extraText(
                                'online_banner_title',
                                'Online Consultation Available',
                              ),
                              description: page.extraText(
                                'online_banner_desc',
                                'Consult from anywhere — connect with ${doctor.fullName} via call or WhatsApp. Same timings as clinic, personalised care at your doorstep.',
                              ),
                              points: onlinePoints,
                              onBook: () =>
                                  onNavigate(ClinicRoute.bookAppointment),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 32,
                        child: BookAppointmentTealCard(settings: settings),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _WeeklyScheduleGlanceCard(
                        settings: settings,
                        timings: timings,
                      ),
                      const SizedBox(height: 16),
                      _OnlineConsultationBanner(
                        title: page.extraText(
                          'online_banner_title',
                          'Online Consultation Available',
                        ),
                        description: page.extraText(
                          'online_banner_desc',
                          'Consult from anywhere — connect with ${doctor.fullName} via call or WhatsApp. Same timings as clinic, personalised care at your doorstep.',
                        ),
                        points: onlinePoints,
                        onBook: () => onNavigate(ClinicRoute.bookAppointment),
                      ),
                      const SizedBox(height: 20),
                      BookAppointmentTealCard(settings: settings),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroLeft(PageContent page) {
    final title1 =
        page.titleLine1.isNotEmpty ? page.titleLine1 : 'Clinic';
    final title2 =
        page.titleLine2.isNotEmpty ? page.titleLine2 : 'Timings';
    final subtitle = page.subtitle.isNotEmpty
        ? page.subtitle
        : 'Visit Us at a Time That Suits You';
    final desc = page.description.isNotEmpty
        ? page.description
        : 'Walk in for in-clinic consultation or connect online from the comfort of your home. We are here to care for you Monday to Saturday, with morning and evening sessions.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Clock Pill Badge ("CLINIC TIMINGS")
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFDDF1EC),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFC4E5DD)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 14,
                color: ClinicColors.primaryTeal,
              ),
              const SizedBox(width: 7),
              Text(
                (page.badgeText.isNotEmpty ? page.badgeText : 'CLINIC TIMINGS')
                    .toUpperCase(),
                style: ClinicTheme.body(
                  size: 11,
                  weight: FontWeight.w700,
                  color: ClinicColors.primaryTeal,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$title1 ',
                style: ClinicTheme.serifDisplay(
                  size: 52,
                  color: ClinicColors.deepTealHeading,
                  height: 1.08,
                ),
              ),
              TextSpan(
                text: title2,
                style: ClinicTheme.serifDisplay(
                  size: 52,
                  color: ClinicColors.primaryTeal,
                  height: 1.08,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: ClinicTheme.serifDisplay(
            size: 24,
            weight: FontWeight.w600,
            color: ClinicColors.textDark,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 510),
          child: Text(
            desc,
            style: ClinicTheme.body(
              size: 14.2,
              color: ClinicColors.textBody,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    ClinicColors.primaryTeal,
                    ClinicColors.primaryTealLight,
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: ClinicColors.primaryTeal.withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => onNavigate(ClinicRoute.bookAppointment),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: Colors.white,
                          size: 17,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Book Appointment',
                          style: ClinicTheme.body(
                            size: 13.5,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            OnlineConsultOutlineButton(
              onPressed: () => onNavigate(ClinicRoute.bookAppointment),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const Wrap(
          spacing: 22,
          runSpacing: 12,
          children: [
            MiniFeatureItem(
              iconKey: 'shield_leaf',
              title: 'Safe & Natural',
              subtitle: 'Gentle Healing',
            ),
            MiniFeatureItem(
              iconKey: 'heart',
              title: 'For All Age Groups',
              subtitle: 'Children to Adults',
            ),
            MiniFeatureItem(
              iconKey: 'shield_check',
              title: 'Personalised Care',
              subtitle: 'Root-Cause Focus',
            ),
          ],
        ),
      ],
    );
  }
}

/// Circular framed doctor portrait with the 3 Timings-specific floating badges.
class _TimingsDoctorPortraitCluster extends StatelessWidget {
  const _TimingsDoctorPortraitCluster({required this.doctor});

  final DoctorProfile doctor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 470,
      height: 365,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 4,
            child: Container(
              width: 334,
              height: 334,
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

          // Top-Right Badge
          Positioned(
            top: 76,
            right: 4,
            child: Container(
              width: 114,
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
                  const SmallLotusIcon(size: 26, color: Color(0xFF5FC3B6)),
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
                      Icons.check_circle_outline_rounded,
                      size: 15,
                      color: ClinicColors.primaryTeal,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom-Left Doctor Identity Card
          Positioned(
            left: 0,
            bottom: 14,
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
                          horizontal: 10,
                          vertical: 3,
                        ),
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

          // Bottom-Right Badge ("Morning & Evening Sessions Available ✓")
          Positioned(
            right: 2,
            bottom: 16,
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
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 18,
                    color: ClinicColors.primaryTeal,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Morning & Evening\nSessions Available',
                        style: ClinicTheme.body(
                          size: 11,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: ClinicColors.primaryTeal,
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

enum _SessionVariant { morning, evening, sunday }

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.variant,
    required this.badgeLabel,
    required this.timeHeading,
    required this.subLabel,
    required this.features,
    required this.footerText,
  });

  final _SessionVariant variant;
  final String badgeLabel;
  final String timeHeading;
  final String subLabel;
  final List<String> features;
  final String footerText;

  @override
  Widget build(BuildContext context) {
    final isEvening = variant == _SessionVariant.evening;
    final isSunday = variant == _SessionVariant.sunday;

    final iconBg = isEvening
        ? Colors.white
        : (isSunday ? const Color(0xFFEF6B61) : ClinicColors.primaryTeal);
    final iconColor = isEvening ? ClinicColors.primaryTeal : Colors.white;
    final iconData = isEvening
        ? Icons.nights_stay_outlined
        : (isSunday ? Icons.event_busy_outlined : Icons.wb_sunny_outlined);

    final footerBg = isEvening
        ? const Color(0xFF0E6C63)
        : (isSunday ? const Color(0xFFFDE5E2) : const Color(0xFFE7F5F1));
    final footerColor = isEvening
        ? Colors.white
        : (isSunday ? const Color(0xFFB5413A) : ClinicColors.deepTealHeading);

    return Container(
      decoration: BoxDecoration(
        color: isEvening ? null : ClinicColors.pureWhite,
        gradient: isEvening
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF137F74), Color(0xFF219E90)],
              )
            : null,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isEvening
              ? Colors.transparent
              : (isSunday
                  ? const Color(0xFFF7D5D2)
                  : ClinicColors.borderLight),
        ),
        boxShadow: ClinicTheme.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(iconData, color: iconColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            badgeLabel,
                            style: ClinicTheme.body(
                              size: 11,
                              weight: FontWeight.w700,
                              color: isEvening
                                  ? const Color(0xFFA9EFE4)
                                  : (isSunday
                                      ? const Color(0xFFDC574F)
                                      : ClinicColors.primaryTeal),
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            timeHeading,
                            style: ClinicTheme.body(
                              size: 21,
                              weight: FontWeight.w800,
                              color: isEvening
                                  ? Colors.white
                                  : ClinicColors.deepTealHeading,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            subLabel,
                            style: ClinicTheme.body(
                              size: 12.2,
                              color: isEvening
                                  ? Colors.white.withValues(alpha: 0.88)
                                  : ClinicColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(
                  height: 1,
                  color: isEvening
                      ? Colors.white.withValues(alpha: 0.2)
                      : ClinicColors.borderLight,
                ),
                const SizedBox(height: 14),
                for (final f in features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isSunday ? Icons.close_rounded : Icons.check_rounded,
                          size: 16,
                          color: isEvening
                              ? const Color(0xFF9DF0E4)
                              : (isSunday
                                  ? const Color(0xFFD95850)
                                  : ClinicColors.primaryTeal),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            f,
                            style: ClinicTheme.body(
                              size: 12.6,
                              color: isEvening
                                  ? Colors.white.withValues(alpha: 0.94)
                                  : ClinicColors.textDark,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            color: footerBg,
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSunday
                      ? Icons.event_busy_outlined
                      : Icons.access_time_rounded,
                  size: 15,
                  color: footerColor,
                ),
                const SizedBox(width: 7),
                Text(
                  footerText,
                  style: ClinicTheme.body(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: footerColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyScheduleGlanceCard extends StatelessWidget {
  const _WeeklyScheduleGlanceCard({
    required this.settings,
    required this.timings,
  });

  final ClinicSettings settings;
  final List<ClinicTiming> timings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.subtleShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 18,
                    color: ClinicColors.primaryTeal,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Weekly Schedule at a Glance',
                    style: ClinicTheme.body(
                      size: 14.5,
                      weight: FontWeight.w700,
                      color: ClinicColors.deepTealHeading,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Morning ${settings.morningHours}  •  Evening ${settings.eveningHours}',
                  style: ClinicTheme.body(
                    size: 11,
                    weight: FontWeight.w600,
                    color: ClinicColors.deepTealHeading,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final maxW = constraints.maxWidth;
              final count = timings.length;
              if (count == 0) return const SizedBox.shrink();
              final useRow = maxW >= 680;
              if (useRow) {
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < count; i++) ...[
                        Expanded(child: _DayScheduleColumn(timing: timings[i])),
                        if (i < count - 1) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in timings)
                    SizedBox(
                      width: (maxW - 8) / 2,
                      child: _DayScheduleColumn(timing: t),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayScheduleColumn extends StatelessWidget {
  const _DayScheduleColumn({required this.timing});

  final ClinicTiming timing;

  @override
  Widget build(BuildContext context) {
    final open = timing.isOpen;
    return Container(
      decoration: BoxDecoration(
        color: open ? const Color(0xFFFAFCFB) : const Color(0xFFFEF5F4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: open ? ClinicColors.borderLight : const Color(0xFFF6D5D2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: open ? const Color(0xFF6FB1B7) : const Color(0xFFEF6B61),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            alignment: Alignment.center,
            child: Text(
              timing.dayName,
              style: ClinicTheme.body(
                size: 11,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.all(5),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wb_sunny_rounded,
                          size: 10.5,
                          color: Color(0xFFE3A018),
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            timing.morningSlot,
                            style: ClinicTheme.body(
                              size: 8.8,
                              weight: FontWeight.w600,
                              color: ClinicColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F4F0),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.nights_stay_rounded,
                          size: 10.5,
                          color: ClinicColors.primaryTeal,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            timing.eveningSlot,
                            style: ClinicTheme.body(
                              size: 8.8,
                              weight: FontWeight.w600,
                              color: ClinicColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 14,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '✕ Closed',
                      style: ClinicTheme.body(
                        size: 11,
                        weight: FontWeight.w700,
                        color: ClinicColors.closedRedText,
                      ),
                    ),
                    Text(
                      'Every Sunday',
                      textAlign: TextAlign.center,
                      style: ClinicTheme.body(
                        size: 9.2,
                        color: ClinicColors.textMuted,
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
}

class _OnlineConsultationBanner extends StatelessWidget {
  const _OnlineConsultationBanner({
    required this.title,
    required this.description,
    required this.points,
    required this.onBook,
  });

  final String title;
  final String description;
  final List<String> points;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F3EE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC5E6DD)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 620;
          final leftInfo = Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: ClinicColors.primaryTeal,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.videocam_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: ClinicTheme.body(
                        size: 14.5,
                        weight: FontWeight.w700,
                        color: ClinicColors.deepTealHeading,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: ClinicTheme.body(
                        size: 11.4,
                        color: ClinicColors.textBody,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final bullets = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final p in points)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 13.5,
                        color: ClinicColors.primaryTeal,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          p,
                          style: ClinicTheme.body(
                            size: 11.2,
                            weight: FontWeight.w600,
                            color: ClinicColors.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );

          final button = ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ClinicColors.primaryTeal,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: onBook,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Book Online Consultation',
                  style: ClinicTheme.body(
                    size: 12.2,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(Icons.arrow_forward_rounded, size: 15),
              ],
            ),
          );

          if (wide) {
            return Row(
              children: [
                Expanded(flex: 44, child: leftInfo),
                const SizedBox(width: 12),
                Expanded(flex: 28, child: bullets),
                const SizedBox(width: 10),
                button,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              leftInfo,
              const SizedBox(height: 12),
              bullets,
              const SizedBox(height: 12),
              button,
            ],
          );
        },
      ),
    );
  }
}
