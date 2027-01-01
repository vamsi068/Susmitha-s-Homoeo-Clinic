import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_image.dart';
import '../widgets/clinic_logo.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Pin-to-pin Treatments Page matching mockup Image 4.
class TreatmentsPage extends StatelessWidget {
  const TreatmentsPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  @override
  Widget build(BuildContext context) {
    final page = data.page('treatments');
    final settings = data.settings;
    final heroBadges = data.highlightsFor('hero_badges').take(3).toList();
    final trustStrip = data.highlightsFor('trust_strip');
    final whyPoints = data.highlightsFor('why_homoeopathy_home');
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. TREATMENTS HERO SECTION
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 32 : 24),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 50,
                        child: _heroLeft(page, heroBadges),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 50,
                        child: _heroRightPhoto(settings, data.treatments.length),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heroLeft(page, heroBadges),
                      const SizedBox(height: 24),
                      _heroRightPhoto(settings, data.treatments.length),
                    ],
                  ),
          ),
        ),

        // 2. TEAL TRUST STRIP
        if (trustStrip.isNotEmpty) TealTrustStrip(items: trustStrip),

        // 3. WHAT WE TREAT — CONDITIONS WE TREAT (DETAILED 4x2 GRID)
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 42),
          child: PageContentContainer(
            child: Column(
              children: [
                SectionTitleBlock(
                  eyebrow: page.extraText('section_eyebrow', 'WHAT WE TREAT'),
                  title: page.extraText(
                      'section_heading', 'Conditions We Treat'),
                  subtitle: page.extraText('section_subheading'),
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final cols = maxW >= 1080
                        ? 4
                        : maxW >= 760
                            ? 2
                            : 1;
                    final cardW = (maxW - (cols - 1) * 16) / cols;

                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final treatment in data.treatments)
                          SizedBox(
                            width: cardW,
                            height: 204,
                            child: TreatmentConditionCard(
                              treatment: treatment,
                              useDetailedList: true,
                              onLearnMore: () => showTreatmentDetailDialog(
                                context,
                                treatment: treatment,
                                settings: settings,
                                onBookWithProblem: (problem) => onNavigate(
                                  ClinicRoute.bookAppointment,
                                  prefillProblem: problem,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                // 4. BOTTOM DUAL SECTION (Why Choose Homoeopathy + Not Sure What You Need CTA)
                const SizedBox(height: 36),
                if (isDesktop)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 66,
                          child: WhyHomoeopathyFeatureCard(
                            eyebrow: page.extraText(
                                'why_eyebrow', 'WHY CHOOSE HOMOEOPATHY?'),
                            heading: page.extraText(
                                'why_heading', 'Healing That Goes Deeper'),
                            description: page.extraText('why_description'),
                            imageUrl: settings.globulesImageUrl,
                            points: whyPoints,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 34,
                          child: _notSureCtaCard(page, settings),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      WhyHomoeopathyFeatureCard(
                        eyebrow: page.extraText(
                            'why_eyebrow', 'WHY CHOOSE HOMOEOPATHY?'),
                        heading: page.extraText(
                            'why_heading', 'Healing That Goes Deeper'),
                        description: page.extraText('why_description'),
                        imageUrl: settings.globulesImageUrl,
                        points: whyPoints,
                      ),
                      const SizedBox(height: 20),
                      _notSureCtaCard(page, settings),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroLeft(PageContent page, List<SiteHighlight> heroBadges) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroBadgePill(text: page.badgeText),
        const SizedBox(height: 14),
        Text(
          page.titleLine1,
          style: ClinicTheme.serifDisplay(
            size: 54,
            color: ClinicColors.deepTealHeading,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'for ',
                style: ClinicTheme.serifDisplay(
                  size: 32,
                  color: ClinicColors.deepTealHeading,
                ),
              ),
              TextSpan(
                text: page.titleLine2,
                style: ClinicTheme.serifDisplay(
                  size: 32,
                  fontStyle: FontStyle.italic,
                  color: ClinicColors.primaryTeal,
                ),
              ),
              TextSpan(
                text: ' ${page.subtitle}',
                style: ClinicTheme.serifDisplay(
                  size: 32,
                  color: ClinicColors.deepTealHeading,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            page.description,
            style: ClinicTheme.body(
              size: 14.2,
              color: ClinicColors.textBody,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 22,
          runSpacing: 12,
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

  Widget _heroRightPhoto(ClinicSettings settings, int categoryCount) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 16 / 9.5,
            child: ClinicImage(
              source: settings.globulesImageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: -12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.97),
              borderRadius: BorderRadius.circular(16),
              boxShadow: ClinicTheme.cardShadow,
              border: Border.all(color: ClinicColors.borderLight),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LotusCaduceusMark(size: 36),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$categoryCount Key Categories',
                      style: ClinicTheme.serifDisplay(
                        size: 17,
                        color: ClinicColors.deepTealHeading,
                      ),
                    ),
                    Text(
                      'Comprehensive Care\nfor All Ages',
                      style: ClinicTheme.body(
                        size: 11,
                        color: ClinicColors.textMuted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.check_circle_rounded,
                  color: ClinicColors.primaryTeal,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _notSureCtaCard(PageContent page, ClinicSettings settings) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E7469), Color(0xFF1A9185)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: ClinicTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            page.extraText('cta_heading', 'Not Sure What You Need?'),
            style: ClinicTheme.serifDisplay(
              size: 24,
              color: Colors.white,
              height: 1.18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            page.extraText('cta_description'),
            style: ClinicTheme.body(
              size: 13.2,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: ClinicColors.deepTealHeading,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              icon: const Icon(Icons.call_rounded,
                  size: 18, color: ClinicColors.primaryTeal),
              label: Text(
                'Call ${settings.phone}',
                style: ClinicTheme.body(
                  size: 14,
                  weight: FontWeight.w700,
                  color: ClinicColors.deepTealHeading,
                ),
              ),
              onPressed: () => ClinicActions.callPhone(settings.phone),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ClinicColors.whatsappGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              onPressed: () =>
                  ClinicActions.openWhatsApp(settings.whatsappNumber),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.chat_rounded, size: 17),
                  const SizedBox(width: 8),
                  Text(
                    'Chat on WhatsApp',
                    style: ClinicTheme.body(
                      size: 13.8,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward_rounded, size: 15),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
