import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_image.dart';
import '../widgets/clinic_logo.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Pin-to-pin About Doctor Page matching mockup Image 5.
class AboutDoctorPage extends StatelessWidget {
  const AboutDoctorPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  @override
  Widget build(BuildContext context) {
    final page = data.page('about');
    final doctor = data.doctor;
    final settings = data.settings;
    final heroBadges = data.highlightsFor('hero_badges');
    final whatIsPoints = data.highlightsFor('what_is_homoeopathy');
    final whyChooseCards = data.highlightsFor('why_choose_us');
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. HERO SECTION
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 26 : 20),
          child: PageContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Breadcrumb Pill
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onNavigate(ClinicRoute.home),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: ClinicColors.borderLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.chevron_left_rounded,
                            size: 16, color: ClinicColors.primaryTeal),
                        Text(
                          'Home  /  ',
                          style: ClinicTheme.body(
                            size: 12,
                            color: ClinicColors.textMuted,
                          ),
                        ),
                        Text(
                          'About Doctor',
                          style: ClinicTheme.body(
                            size: 12,
                            weight: FontWeight.w600,
                            color: ClinicColors.deepTealHeading,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 52,
                        child: _aboutHeroLeft(
                            page, doctor, settings, heroBadges),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 48,
                        child: Center(
                          child: DoctorHeroPortraitCluster(
                            doctor: doctor,
                            settings: settings,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _aboutHeroLeft(page, doctor, settings, heroBadges),
                      const SizedBox(height: 24),
                      Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: DoctorHeroPortraitCluster(
                            doctor: doctor,
                            settings: settings,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),

        // 2. MY APPROACH — ABOUT DR. SUSMITHA
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 42),
          child: PageContentContainer(
            child: Column(
              children: [
                SectionTitleBlock(
                  eyebrow: page.extraText('approach_eyebrow', 'MY APPROACH'),
                  title: page.extraText('approach_heading', 'About Dr. Susmitha'),
                  subtitle: doctor.shortBio,
                ),
                const SizedBox(height: 30),
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 50, child: _doctorStoryVisual(doctor, settings)),
                      const SizedBox(width: 24),
                      Expanded(flex: 50, child: _approachHighlightsCard(doctor)),
                    ],
                  )
                else
                  Column(
                    children: [
                      _doctorStoryVisual(doctor, settings),
                      const SizedBox(height: 24),
                      _approachHighlightsCard(doctor),
                    ],
                  ),
              ],
            ),
          ),
        ),

        // 3. WHAT IS HOMOEOPATHY? BAND
        Container(
          color: const Color(0xFFEAF5F2),
          padding: const EdgeInsets.symmetric(vertical: 42),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 52,
                        child: _whatIsHomoeopathyText(page, whatIsPoints),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 48,
                        child: _homoeopathyPhotoWithBadge(settings),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _whatIsHomoeopathyText(page, whatIsPoints),
                      const SizedBox(height: 24),
                      _homoeopathyPhotoWithBadge(settings),
                    ],
                  ),
          ),
        ),

        // 4. WHY CHOOSE SUSMITHA'S HOMOEO CLINIC
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.only(top: 42, bottom: 44),
          child: PageContentContainer(
            child: Column(
              children: [
                SectionTitleBlock(
                  eyebrow:
                      page.extraText('why_choose_eyebrow', 'WHY CHOOSE US'),
                  title: page.extraText(
                    'why_choose_heading',
                    "Why Choose Susmitha's Homoeo Clinic",
                  ),
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final cols = maxW >= 1120
                        ? 6
                        : maxW >= 780
                            ? 3
                            : maxW >= 500
                                ? 2
                                : 1;
                    final cardW = (maxW - (cols - 1) * 14) / cols;

                    return Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        for (final item in whyChooseCards)
                          SizedBox(
                            width: cardW,
                            height: 192,
                            child: _whyChooseCard(item),
                          ),
                        SizedBox(
                          width: cardW,
                          height: 192,
                          child: _timingsMiniCard(settings),
                        ),
                        SizedBox(
                          width: cardW,
                          height: 192,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: ClinicImage(
                              source: settings.onlineConsultImageUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _aboutHeroLeft(
    PageContent page,
    DoctorProfile doctor,
    ClinicSettings settings,
    List<SiteHighlight> heroBadges,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroBadgePill(text: page.badgeText),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '${doctor.displayHeadingPrefix} ',
                style: ClinicTheme.serifDisplay(
                  size: 46,
                  color: ClinicColors.deepTealHeading,
                  height: 1.12,
                ),
              ),
              TextSpan(
                text: doctor.displayHeadingHighlight,
                style: ClinicTheme.serifDisplay(
                  size: 46,
                  color: ClinicColors.primaryTeal,
                  height: 1.12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          doctor.heroSubtitle,
          style: ClinicTheme.body(
            size: 14.2,
            color: ClinicColors.textBody,
            height: 1.58,
          ),
        ),
        const SizedBox(height: 16),

        // Doctor Credential Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ClinicColors.borderLight),
            boxShadow: ClinicTheme.subtleShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LotusCaduceusMark(size: 48),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.fullName,
                    style: ClinicTheme.serifDisplay(
                      size: 18,
                      color: ClinicColors.deepTealHeading,
                      height: 1.15,
                    ),
                  ),
                  Text(
                    doctor.qualifications,
                    style: ClinicTheme.body(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: ClinicColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_outlined,
                        size: 14,
                        color: ClinicColors.primaryTeal,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Regd No : ${doctor.registrationNo}',
                        style: ClinicTheme.body(
                          size: 11.8,
                          weight: FontWeight.w500,
                          color: ClinicColors.textBody,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: ClinicColors.primaryTeal,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.check_rounded,
                            size: 13, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          doctor.roleTitle,
                          style: ClinicTheme.body(
                            size: 11,
                            weight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            WhatsAppBookButton(
              phone: settings.phone,
              onPressed: () =>
                  ClinicActions.openWhatsApp(settings.whatsappNumber),
            ),
            OnlineConsultOutlineButton(
              onPressed: () => onNavigate(ClinicRoute.bookAppointment),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            for (final badge in heroBadges)
              MiniFeatureItem(
                iconKey: badge.iconKey,
                title: badge.title,
                subtitle: badge.subtitle,
              ),
          ],
        ),
      ],
    );
  }

  Widget _doctorStoryVisual(DoctorProfile doctor, ClinicSettings settings) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 52,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 4 / 3.4,
                  child: ClinicImage(
                    source: doctor.deskPhotoUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                right: -18,
                bottom: -10,
                child: Container(
                  width: 112,
                  height: 84,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: ClinicTheme.cardShadow,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ClinicImage(
                    source: settings.globulesImageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 28),
        Expanded(
          flex: 48,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6F3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ClinicColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '“',
                  style: ClinicTheme.serifDisplay(
                    size: 38,
                    color: ClinicColors.primaryTeal,
                    height: 0.7,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '“${doctor.quote}”',
                  style: ClinicTheme.body(
                    size: 13.2,
                    weight: FontWeight.w500,
                    color: ClinicColors.deepTealHeading,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '— ${doctor.fullName}',
                    style: ClinicTheme.body(
                      size: 12,
                      weight: FontWeight.w700,
                      color: ClinicColors.primaryTeal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _approachHighlightsCard(DoctorProfile doctor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.cardShadow,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoCol = constraints.maxWidth >= 380;
          return Wrap(
            spacing: 20,
            runSpacing: 22,
            children: [
              for (final h in doctor.approachHighlights)
                SizedBox(
                  width: twoCol
                      ? (constraints.maxWidth - 20) / 2
                      : constraints.maxWidth,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFF289D90),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          clinicIconFromKey(h.icon),
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.title,
                              style: ClinicTheme.body(
                                size: 13.8,
                                weight: FontWeight.w700,
                                color: ClinicColors.deepTealHeading,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              h.subtitle,
                              style: ClinicTheme.body(
                                size: 12.2,
                                color: ClinicColors.textBody,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _whatIsHomoeopathyText(
    PageContent page,
    List<SiteHighlight> points,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroBadgePill(
          text: page.extraText('homoeo_badge', 'ABOUT HOMOEOPATHY'),
        ),
        const SizedBox(height: 12),
        Text(
          page.extraText('homoeo_heading', 'What is Homoeopathy?'),
          style: ClinicTheme.serifDisplay(
            size: 32,
            color: ClinicColors.deepTealHeading,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          page.extraText('homoeo_description'),
          style: ClinicTheme.body(size: 13.8, color: ClinicColors.textBody),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 380;
            return Wrap(
              spacing: 18,
              runSpacing: 16,
              children: [
                for (final p in points)
                  SizedBox(
                    width: twoCol
                        ? (constraints.maxWidth - 18) / 2
                        : constraints.maxWidth,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          clinicIconFromKey(p.iconKey),
                          color: ClinicColors.primaryTeal,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.title,
                                style: ClinicTheme.body(
                                  size: 13.2,
                                  weight: FontWeight.w700,
                                  color: ClinicColors.textDark,
                                ),
                              ),
                              Text(
                                p.subtitle,
                                style: ClinicTheme.body(
                                  size: 11.8,
                                  color: ClinicColors.textBody,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: () => onNavigate(ClinicRoute.whyHomoeopathy),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Learn More About Homoeopathy',
                style: ClinicTheme.body(
                  size: 13,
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
    );
  }

  Widget _homoeopathyPhotoWithBadge(ClinicSettings settings) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 16 / 9.2,
            child: ClinicImage(
              source: settings.globulesImageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          right: 14,
          bottom: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(12),
              boxShadow: ClinicTheme.cardShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: ClinicColors.primaryTeal,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gentle Healing',
                      style: ClinicTheme.body(
                        size: 12.2,
                        weight: FontWeight.w700,
                        color: ClinicColors.deepTealHeading,
                      ),
                    ),
                    Text(
                      'Lasting Relief\nFor Acute & Chronic Complaints',
                      style: ClinicTheme.body(
                        size: 10.2,
                        color: ClinicColors.textMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _whyChooseCard(SiteHighlight item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.subtleShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: ClinicColors.softMintBg,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: item.iconKey == 'lotus'
                  ? const SmallLotusIcon(
                      size: 20, color: ClinicColors.primaryTeal)
                  : Icon(
                      clinicIconFromKey(item.iconKey),
                      size: 20,
                      color: ClinicColors.primaryTeal,
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: ClinicTheme.body(
              size: 13,
              weight: FontWeight.w700,
              color: ClinicColors.deepTealHeading,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.subtitle,
            textAlign: TextAlign.center,
            style: ClinicTheme.body(
              size: 11.2,
              color: ClinicColors.textMuted,
              height: 1.38,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _timingsMiniCard(ClinicSettings settings) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.subtleShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 16, color: ClinicColors.primaryTeal),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Clinic Timings',
                  style: ClinicTheme.body(
                    size: 12.6,
                    weight: FontWeight.w700,
                    color: ClinicColors.deepTealHeading,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            '${settings.daysShort} : Morning\n${settings.morningHours}\nEvening : ${settings.eveningHours}',
            style: ClinicTheme.body(
              size: 10.6,
              color: ClinicColors.textBody,
              height: 1.35,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          InkWell(
            onTap: () => ClinicActions.openWhatsApp(settings.whatsappNumber),
            child: Row(
              children: [
                const Icon(Icons.chat_rounded,
                    size: 16, color: ClinicColors.whatsappGreen),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chat on WhatsApp →',
                        style: ClinicTheme.body(
                          size: 10.2,
                          weight: FontWeight.w600,
                          color: ClinicColors.primaryTeal,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        settings.phone,
                        style: ClinicTheme.body(
                          size: 13.2,
                          weight: FontWeight.w800,
                          color: ClinicColors.deepTealHeading,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
