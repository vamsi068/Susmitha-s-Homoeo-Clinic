import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_image.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Dedicated Why Homoeopathy Page sharing the exact same Header, Footer,
/// color system, and Supabase-driven content.
class WhyHomoeopathyPage extends StatelessWidget {
  const WhyHomoeopathyPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  @override
  Widget build(BuildContext context) {
    final page = data.page('why_homoeopathy');
    final settings = data.settings;
    final trustStrip = data.highlightsFor('trust_strip');
    final whatIsPoints = data.highlightsFor('what_is_homoeopathy');
    final whyChoose = data.highlightsFor('why_choose_us');
    final whyHomePoints = data.highlightsFor('why_homoeopathy_home');
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 36 : 24),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 52, child: _heroCopy(page, settings)),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 48,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: AspectRatio(
                            aspectRatio: 16 / 10,
                            child: ClinicImage(
                              source: settings.globulesImageUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heroCopy(page, settings),
                      const SizedBox(height: 22),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: ClinicImage(
                            source: settings.globulesImageUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (trustStrip.isNotEmpty) TealTrustStrip(items: trustStrip),
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 42),
          child: PageContentContainer(
            child: Column(
              children: [
                SectionTitleBlock(
                  eyebrow: 'HOLISTIC SYSTEM',
                  title: page.extraText(
                      'what_is_heading', 'What is Homoeopathy?'),
                  subtitle: page.extraText('what_is_description'),
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final cols = maxW >= 960
                        ? 4
                        : maxW >= 600
                            ? 2
                            : 1;
                    final cardW = (maxW - (cols - 1) * 16) / cols;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final item in whatIsPoints)
                          SizedBox(
                            width: cardW,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: ClinicColors.pureWhite,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: ClinicColors.borderLight),
                                boxShadow: ClinicTheme.subtleShadow,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(
                                      color: ClinicColors.softMintBg,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      clinicIconFromKey(item.iconKey),
                                      color: ClinicColors.primaryTeal,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    item.title,
                                    style: ClinicTheme.body(
                                      size: 15,
                                      weight: FontWeight.w700,
                                      color: ClinicColors.deepTealHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.subtitle,
                                    style: ClinicTheme.body(
                                      size: 13,
                                      color: ClinicColors.textBody,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 36),
                SectionTitleBlock(
                  eyebrow: 'WHY CHOOSE US',
                  title: "Why Choose ${settings.clinicName}",
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final cols = maxW >= 960
                        ? 4
                        : maxW >= 600
                            ? 2
                            : 1;
                    final cardW = (maxW - (cols - 1) * 16) / cols;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final item in whyChoose)
                          SizedBox(
                            width: cardW,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: ClinicColors.softMintCard,
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: ClinicColors.borderLight),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    clinicIconFromKey(item.iconKey),
                                    color: ClinicColors.primaryTeal,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    item.title,
                                    style: ClinicTheme.body(
                                      size: 14.5,
                                      weight: FontWeight.w700,
                                      color: ClinicColors.deepTealHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.subtitle,
                                    style: ClinicTheme.body(
                                      size: 12.8,
                                      color: ClinicColors.textBody,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 36),
                if (isDesktop)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 65,
                          child: WhyHomoeopathyFeatureCard(
                            eyebrow: 'NATURAL & EFFECTIVE',
                            heading: 'Healing That Goes Deeper',
                            description: page.description,
                            imageUrl: settings.globulesImageUrl,
                            points: whyHomePoints,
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
                  BookAppointmentTealCard(settings: settings),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroCopy(PageContent page, ClinicSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroBadgePill(text: page.badgeText),
        const SizedBox(height: 14),
        Text(
          page.titleLine1,
          style: ClinicTheme.serifDisplay(
            size: 50,
            color: ClinicColors.deepTealHeading,
            height: 1.08,
          ),
        ),
        Text(
          page.titleLine2,
          style: ClinicTheme.serifDisplay(
            size: 50,
            color: ClinicColors.primaryTeal,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          page.subtitle,
          style: ClinicTheme.body(
            size: 18,
            weight: FontWeight.w500,
            color: ClinicColors.textDark,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          page.description,
          style: ClinicTheme.body(size: 14.2, color: ClinicColors.textBody),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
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
      ],
    );
  }
}
