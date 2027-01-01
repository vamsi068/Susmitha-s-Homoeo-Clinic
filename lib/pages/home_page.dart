import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Pin-to-pin Home Page matching mockup Image 3.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  @override
  Widget build(BuildContext context) {
    final page = data.page('home');
    final settings = data.settings;
    final doctor = data.doctor;
    final heroBadges = data.highlightsFor('hero_badges').take(3).toList();
    final trustStrip = data.highlightsFor('trust_strip');
    final whyPoints = data.highlightsFor('why_homoeopathy_home');
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. HERO SECTION
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 32 : 24),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 52,
                        child: _heroTextColumn(page, settings, heroBadges),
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
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heroTextColumn(page, settings, heroBadges),
                      const SizedBox(height: 28),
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
          ),
        ),

        // 2. TEAL TRUST STRIP
        if (trustStrip.isNotEmpty) TealTrustStrip(items: trustStrip),

        // 3. CONDITIONS WE TREAT (4x2 GRID)
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 42),
          child: PageContentContainer(
            child: Column(
              children: [
                SectionTitleBlock(
                  eyebrow: page.extraText('treatments_eyebrow', 'OUR TREATMENTS'),
                  title: page.extraText(
                      'treatments_heading', 'Conditions We Treat'),
                  subtitle: page.extraText('treatments_subheading'),
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final crossCount = maxW >= 1080
                        ? 4
                        : maxW >= 760
                            ? 2
                            : 1;
                    final cardWidth =
                        (maxW - (crossCount - 1) * 16) / crossCount;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final treatment in data.treatments)
                          SizedBox(
                            width: cardWidth,
                            height: 178,
                            child: TreatmentConditionCard(
                              treatment: treatment,
                              useDetailedList: false,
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

                // 4. BOTTOM DUAL SECTION (Why Homoeopathy + Book Appointment Teal Card)
                const SizedBox(height: 36),
                if (isDesktop)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 65,
                          child: WhyHomoeopathyFeatureCard(
                            eyebrow:
                                page.extraText('why_eyebrow', 'WHY HOMOEOPATHY?'),
                            heading: page.extraText(
                                'why_heading', 'Healing That Goes Deeper'),
                            description: page.extraText('why_description'),
                            imageUrl: settings.globulesImageUrl,
                            points: whyPoints,
                            onKnowMore: () =>
                                onNavigate(ClinicRoute.whyHomoeopathy),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 35,
                          child: BookAppointmentTealCard(settings: settings),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      WhyHomoeopathyFeatureCard(
                        eyebrow:
                            page.extraText('why_eyebrow', 'WHY HOMOEOPATHY?'),
                        heading: page.extraText(
                            'why_heading', 'Healing That Goes Deeper'),
                        description: page.extraText('why_description'),
                        imageUrl: settings.globulesImageUrl,
                        points: whyPoints,
                        onKnowMore: () =>
                            onNavigate(ClinicRoute.whyHomoeopathy),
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

  Widget _heroTextColumn(
    PageContent page,
    ClinicSettings settings,
    List<SiteHighlight> heroBadges,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroBadgePill(text: page.badgeText),
        const SizedBox(height: 16),
        Text(
          page.titleLine1,
          style: ClinicTheme.serifDisplay(
            size: 52,
            color: ClinicColors.deepTealHeading,
            height: 1.08,
          ),
        ),
        Text(
          page.titleLine2,
          style: ClinicTheme.serifDisplay(
            size: 52,
            color: ClinicColors.primaryTeal,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          page.subtitle,
          style: ClinicTheme.body(
            size: 20,
            weight: FontWeight.w500,
            color: ClinicColors.textDark,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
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
        const SizedBox(height: 24),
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
}
