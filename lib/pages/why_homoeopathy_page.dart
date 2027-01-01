import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_image.dart';
import '../widgets/clinic_logo.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Pin-to-pin Why Homoeopathy Page matching the uploaded mockup,
/// driven dynamically from Supabase `page_contents`, `site_highlights`,
/// `doctor_profile`, and `clinic_settings`.
class WhyHomoeopathyPage extends StatelessWidget {
  const WhyHomoeopathyPage({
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

  List<_LifeStageData> _extraLifeStages(PageContent page) {
    final raw = page.extra['life_stages'];
    if (raw is List && raw.isNotEmpty) {
      final parsed = raw
          .whereType<Map<String, dynamic>>()
          .map(
            (m) => _LifeStageData(
              title: m['title'] as String? ?? '',
              iconKey: m['icon'] as String? ?? 'person',
              imageUrl: m['image'] as String? ?? '',
              description: m['description'] as String? ?? '',
            ),
          )
          .toList();
      if (parsed.isNotEmpty) return parsed;
    }
    return const [
      _LifeStageData(
        title: 'Children',
        iconKey: 'children',
        imageUrl: 'assets/images/stage_children.jpg',
        description:
            'Gentle, safe and effective for immunity, growth, allergies, cough, fever & behavioural concerns.',
      ),
      _LifeStageData(
        title: 'Women',
        iconKey: 'women',
        imageUrl: 'assets/images/stage_women.jpg',
        description:
            'Support for menstrual issues, PCOD, thyroid, skin, hair, fertility and overall hormonal balance.',
      ),
      _LifeStageData(
        title: 'Adults',
        iconKey: 'person',
        imageUrl: 'assets/images/stage_adults.jpg',
        description:
            'Relief in lifestyle disorders, digestive issues, stress, migraine, skin & respiratory complaints.',
      ),
      _LifeStageData(
        title: 'Elderly',
        iconKey: 'people',
        imageUrl: 'assets/images/stage_elderly.jpg',
        description:
            'Safe long-term care for joint pain, arthritis, chronic weakness and age-related complaints.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final page = data.page('why_homoeopathy');
    final settings = data.settings;
    final doctor = data.doctor;
    final trustStrip = data.highlightsFor('trust_strip');
    final approachItems = data.highlightsFor('homoeopathy_approach').isNotEmpty
        ? data.highlightsFor('homoeopathy_approach')
        : const [
            SiteHighlight(
              sectionKey: 'homoeopathy_approach',
              slug: 'approach-1',
              title: 'Treats the Root Cause',
              subtitle:
                  'Identifies the underlying cause of illness instead of only suppressing symptoms for short-term comfort.',
              iconKey: 'person',
              displayOrder: 1,
            ),
            SiteHighlight(
              sectionKey: 'homoeopathy_approach',
              slug: 'approach-2',
              title: 'Gentle & Natural',
              subtitle:
                  'Safe, diluted natural medicines with no harmful side effects or dependency, suitable for daily use.',
              iconKey: 'leaf',
              displayOrder: 2,
            ),
            SiteHighlight(
              sectionKey: 'homoeopathy_approach',
              slug: 'approach-3',
              title: 'Treats the Whole Person',
              subtitle:
                  'Considers physical, mental and emotional health, lifestyle, habits and individual constitution.',
              iconKey: 'heart',
              displayOrder: 3,
            ),
            SiteHighlight(
              sectionKey: 'homoeopathy_approach',
              slug: 'approach-4',
              title: 'Boosts Natural Healing',
              subtitle:
                  "Stimulates the body's innate self-healing ability to restore balance and long-term wellness.",
              iconKey: 'shield_leaf',
              displayOrder: 4,
            ),
          ];

    final conventionalPoints =
        _extraStringList(page, 'conventional_points', const [
      'Often focuses on temporary symptom suppression',
      'May have side effects with long-term use',
      'Risk of recurrence of complaints',
      'Multiple medicines for multiple symptoms',
    ]);

    final homoeoWayPoints = _extraStringList(page, 'homoeo_way_points', const [
      'Addresses root cause & underlying susceptibility',
      'Safe, natural & well-tolerated',
      'Aims for long-term, lasting relief',
      'One personalised remedy for the whole person',
    ]);

    final lifeStages = _extraLifeStages(page);
    final isDesktop = MediaQuery.sizeOf(context).width >= 980;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. HERO SECTION (Why Homoeopathy? + Doctor Portrait & 3 Floating Cards)
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 30 : 22),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 52, child: _heroLeft(page, settings)),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 48,
                        child: Center(
                          child: _WhyHomoeopathyPortraitCluster(doctor: doctor),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heroLeft(page, settings),
                      const SizedBox(height: 24),
                      Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child:
                              _WhyHomoeopathyPortraitCluster(doctor: doctor),
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        // 2. FULL-WIDTH TEAL TRUST STRIP
        if (trustStrip.isNotEmpty) TealTrustStrip(items: trustStrip),

        // 3. THE HOMOEOPATHIC APPROACH — MORE THAN SYMPTOM RELIEF / ROOT-CAUSE
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.only(top: 38, bottom: 28),
          child: PageContentContainer(
            child: Column(
              children: [
                _approachHeader(page),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxW = constraints.maxWidth;
                    final cols = maxW >= 1020
                        ? 4
                        : maxW >= 620
                            ? 2
                            : 1;
                    final cardW = (maxW - (cols - 1) * 16) / cols;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final item in approachItems)
                          SizedBox(
                            width: cardW,
                            child: _ApproachPrincipleCard(item: item),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // 4. COMPARISON BAND (Conventional vs The Homoeopathy Way + Globules Photo)
        Container(
          color: const Color(0xFFF3FAF8),
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: PageContentContainer(
            child: isDesktop
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 35,
                          child: _ConventionalCareCard(
                            title: page.extraText(
                              'conventional_title',
                              'Conventional Symptom Care',
                            ),
                            points: conventionalPoints,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 36,
                          child: _HomoeopathyWayCard(
                            title: page.extraText(
                              'homoeo_way_title',
                              'The Homoeopathy Way',
                            ),
                            points: homoeoWayPoints,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 29,
                          child: _PersonalisedMedicinePhotoCard(
                            imageUrl: settings.globulesImageUrl,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      _ConventionalCareCard(
                        title: page.extraText(
                          'conventional_title',
                          'Conventional Symptom Care',
                        ),
                        points: conventionalPoints,
                      ),
                      const SizedBox(height: 16),
                      _HomoeopathyWayCard(
                        title: page.extraText(
                          'homoeo_way_title',
                          'The Homoeopathy Way',
                        ),
                        points: homoeoWayPoints,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 210,
                        child: _PersonalisedMedicinePhotoCard(
                          imageUrl: settings.globulesImageUrl,
                        ),
                      ),
                    ],
                  ),
          ),
        ),

        // 5. WHO IT HELPS (4 LIFE-STAGE CARDS) + ACUTE & CHRONIC COMPLAINTS CARD
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: 71,
                        child: _whoItHelpsSection(page, lifeStages),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 29,
                        child: _AcuteChronicCard(
                          heading: page.extraText(
                            'acute_chronic_heading',
                            'Homoeopathy for Acute\n& Chronic Complaints',
                          ),
                          acuteTitle:
                              page.extraText('acute_title', 'Acute Complaints'),
                          acuteDesc: page.extraText(
                            'acute_description',
                            'Fever, cough, cold, pain, infections — quick, gentle relief when you need it.',
                          ),
                          chronicTitle: page.extraText(
                            'chronic_title',
                            'Chronic Complaints',
                          ),
                          chronicDesc: page.extraText(
                            'chronic_description',
                            'Asthma, skin, joint pain, digestive, hormonal & lifestyle disorders — deep, long-term healing.',
                          ),
                          settings: settings,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _whoItHelpsSection(page, lifeStages),
                      const SizedBox(height: 22),
                      _AcuteChronicCard(
                        heading: page.extraText(
                          'acute_chronic_heading',
                          'Homoeopathy for Acute\n& Chronic Complaints',
                        ),
                        acuteTitle:
                            page.extraText('acute_title', 'Acute Complaints'),
                        acuteDesc: page.extraText(
                          'acute_description',
                          'Fever, cough, cold, pain, infections — quick, gentle relief when you need it.',
                        ),
                        chronicTitle: page.extraText(
                          'chronic_title',
                          'Chronic Complaints',
                        ),
                        chronicDesc: page.extraText(
                          'chronic_description',
                          'Asthma, skin, joint pain, digestive, hormonal & lifestyle disorders — deep, long-term healing.',
                        ),
                        settings: settings,
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _heroLeft(PageContent page, ClinicSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HeroBadgePill(
          text: page.badgeText.isNotEmpty ? page.badgeText : 'WHY HOMOEOPATHY',
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Why ',
                style: ClinicTheme.serifDisplay(
                  size: 52,
                  color: ClinicColors.deepTealHeading,
                  height: 1.08,
                ),
              ),
              TextSpan(
                text: 'Homoeopathy?',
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
          'Healing That Treats the Root Cause,\nNot Just the Symptoms.',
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
            page.description.isNotEmpty
                ? page.description
                : "A safe, natural and time-tested system of medicine that supports the body's own healing ability — for lasting relief in acute and chronic complaints.",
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
        const SizedBox(height: 22),
        const Wrap(
          spacing: 22,
          runSpacing: 12,
          children: [
            MiniFeatureItem(
              iconKey: 'shield_leaf',
              title: 'Natural & Safe',
              subtitle: 'No Side Effects',
            ),
            MiniFeatureItem(
              iconKey: 'heart',
              title: 'Gentle Treatment',
              subtitle: 'For All Ages',
            ),
            MiniFeatureItem(
              iconKey: 'shield_check',
              title: 'Root-Cause Focus',
              subtitle: 'Lasting Relief',
            ),
          ],
        ),
      ],
    );
  }

  Widget _approachHeader(PageContent page) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 34, height: 1, color: const Color(0xFFB7DDD5)),
            const SizedBox(width: 10),
            Text(
              page
                  .extraText('approach_eyebrow', 'THE HOMOEOPATHIC APPROACH')
                  .toUpperCase(),
              style: ClinicTheme.body(
                size: 11.5,
                weight: FontWeight.w700,
                color: ClinicColors.primaryTeal,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 10),
            Container(width: 34, height: 1, color: const Color(0xFFB7DDD5)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          page.extraText('approach_heading', 'More Than Symptom Relief'),
          textAlign: TextAlign.center,
          style: ClinicTheme.serifDisplay(
            size: 32,
            color: ClinicColors.deepTealHeading,
          ),
        ),
        Text(
          page.extraText('approach_highlight', 'Root-Cause'),
          textAlign: TextAlign.center,
          style: ClinicTheme.serifDisplay(
            size: 28,
            color: ClinicColors.primaryTeal,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          page.extraText(
            'approach_subtitle',
            'Homoeopathy looks deeper — understanding you as a whole and supporting your natural vitality.',
          ),
          textAlign: TextAlign.center,
          style: ClinicTheme.body(size: 13.6, color: ClinicColors.textBody),
        ),
      ],
    );
  }

  Widget _whoItHelpsSection(PageContent page, List<_LifeStageData> stages) {
    return Column(
      children: [
        SectionTitleBlock(
          eyebrow: page.extraText('who_eyebrow', 'WHO IT HELPS'),
          title: page.extraText(
            'who_heading',
            'Benefits for Everyone, Every Stage of Life',
          ),
          subtitle: page.extraText(
            'who_subtitle',
            'From infants to elderly — homoeopathy is gentle enough for all.',
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            if (maxW >= 680) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < stages.length; i++) ...[
                      Expanded(
                        child: _LifeStageCard(
                          stage: stages[i],
                          onLearnMore: () =>
                              onNavigate(ClinicRoute.treatments),
                        ),
                      ),
                      if (i < stages.length - 1)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Center(
                            child: Icon(
                              Icons.arrow_right_alt_rounded,
                              size: 18,
                              color: Color(0xFF8EC5BD),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              );
            }
            final cols = maxW >= 420 ? 2 : 1;
            final cardW = (maxW - (cols - 1) * 12) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final s in stages)
                  SizedBox(
                    width: cardW,
                    child: _LifeStageCard(
                      stage: s,
                      onLearnMore: () => onNavigate(ClinicRoute.treatments),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _WhyHomoeopathyPortraitCluster extends StatelessWidget {
  const _WhyHomoeopathyPortraitCluster({required this.doctor});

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

          // Top-Right Floating Card ("Treats the Whole Person / Body • Mind • Lifestyle ✓")
          Positioned(
            top: 52,
            right: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                boxShadow: ClinicTheme.cardShadow,
                border: Border.all(color: ClinicColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LotusCaduceusMark(size: 36),
                  const SizedBox(width: 9),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Treats the\nWhole Person',
                        style: ClinicTheme.body(
                          size: 11.8,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Body • Mind • Lifestyle',
                            style: ClinicTheme.body(
                              size: 9.8,
                              color: ClinicColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: ClinicColors.primaryTeal,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom-Left Floating Card ("Gentle Healing / No Harmful Side Effects")
          Positioned(
            left: 0,
            bottom: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.97),
                borderRadius: BorderRadius.circular(14),
                boxShadow: ClinicTheme.cardShadow,
                border: Border.all(color: ClinicColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: ClinicColors.softMintBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco_outlined,
                      size: 19,
                      color: ClinicColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Gentle Healing',
                        style: ClinicTheme.body(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                      Text(
                        'No Harmful Side Effects',
                        style: ClinicTheme.body(
                          size: 10.8,
                          color: ClinicColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom-Right Floating Card ("Acute & Chronic Care / Long-Term Wellbeing ✓")
          Positioned(
            right: 2,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.97),
                borderRadius: BorderRadius.circular(14),
                boxShadow: ClinicTheme.cardShadow,
                border: Border.all(color: ClinicColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: ClinicColors.softMintBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_outlined,
                      size: 17,
                      color: ClinicColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Acute & Chronic Care',
                        style: ClinicTheme.body(
                          size: 12.2,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Long-Term Wellbeing',
                            style: ClinicTheme.body(
                              size: 10.4,
                              color: ClinicColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.check_rounded,
                            size: 12,
                            color: ClinicColors.primaryTeal,
                          ),
                        ],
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

class _ApproachPrincipleCard extends StatelessWidget {
  const _ApproachPrincipleCard({required this.item});

  final SiteHighlight item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.subtleShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFE3F5F1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              clinicIconFromKey(item.iconKey),
              color: ClinicColors.primaryTeal,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: ClinicTheme.body(
                    size: 13.6,
                    weight: FontWeight.w700,
                    color: ClinicColors.deepTealHeading,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: ClinicTheme.body(
                    size: 11.6,
                    color: ClinicColors.textBody,
                    height: 1.45,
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

class _ConventionalCareCard extends StatelessWidget {
  const _ConventionalCareCard({
    required this.title,
    required this.points,
  });

  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.subtleShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.medication_outlined,
                color: ClinicColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: ClinicTheme.serifDisplay(
                    size: 19,
                    color: ClinicColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.cancel_rounded,
                      size: 16,
                      color: Color(0xFF93A5A2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p,
                      style: ClinicTheme.body(
                        size: 12.6,
                        color: ClinicColors.textBody,
                        height: 1.4,
                      ),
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

class _HomoeopathyWayCard extends StatelessWidget {
  const _HomoeopathyWayCard({
    required this.title,
    required this.points,
  });

  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF148377), Color(0xFF28A496)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: ClinicTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SmallLotusIcon(size: 20, color: Color(0xFFA7F0E4)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: ClinicTheme.serifDisplay(
                    size: 19,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p,
                      style: ClinicTheme.body(
                        size: 12.6,
                        color: Colors.white.withValues(alpha: 0.95),
                        height: 1.4,
                      ),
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

class _PersonalisedMedicinePhotoCard extends StatelessWidget {
  const _PersonalisedMedicinePhotoCard({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClinicImage(source: imageUrl, fit: BoxFit.cover),
          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(12),
                boxShadow: ClinicTheme.subtleShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: ClinicColors.primaryTeal,
                  ),
                  const SizedBox(width: 7),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Personalised Medicine',
                        style: ClinicTheme.body(
                          size: 11.4,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Tailored to each individual',
                            style: ClinicTheme.body(
                              size: 9.8,
                              color: ClinicColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: ClinicColors.primaryTeal,
                          ),
                        ],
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

class _LifeStageData {
  const _LifeStageData({
    required this.title,
    required this.iconKey,
    required this.imageUrl,
    required this.description,
  });

  final String title;
  final String iconKey;
  final String imageUrl;
  final String description;
}

class _LifeStageCard extends StatelessWidget {
  const _LifeStageCard({
    required this.stage,
    required this.onLearnMore,
  });

  final _LifeStageData stage;
  final VoidCallback onLearnMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.subtleShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top strip: soft icon on left + stage photo on right (exact mockup match)
          SizedBox(
            height: 68,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 52,
                  color: const Color(0xFFF3FAF8),
                  alignment: Alignment.center,
                  child: Icon(
                    clinicIconFromKey(stage.iconKey),
                    size: 24,
                    color: ClinicColors.primaryTeal,
                  ),
                ),
                Expanded(
                  child: ClinicImage(
                    source: stage.imageUrl,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stage.title,
                  style: ClinicTheme.body(
                    size: 13.8,
                    weight: FontWeight.w700,
                    color: ClinicColors.deepTealHeading,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stage.description,
                  style: ClinicTheme.body(
                    size: 11.2,
                    color: ClinicColors.textBody,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: onLearnMore,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Learn More',
                        style: ClinicTheme.body(
                          size: 11.5,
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AcuteChronicCard extends StatelessWidget {
  const _AcuteChronicCard({
    required this.heading,
    required this.acuteTitle,
    required this.acuteDesc,
    required this.chronicTitle,
    required this.chronicDesc,
    required this.settings,
  });

  final String heading;
  final String acuteTitle;
  final String acuteDesc;
  final String chronicTitle;
  final String chronicDesc;
  final ClinicSettings settings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14857A), Color(0xFF28A496)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: ClinicTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: ClinicTheme.serifDisplay(
              size: 19,
              color: Colors.white,
              height: 1.22,
            ),
          ),
          const SizedBox(height: 14),
          _complaintBox(
            icon: Icons.bolt_rounded,
            title: acuteTitle,
            description: acuteDesc,
          ),
          const SizedBox(height: 10),
          _complaintBox(
            icon: Icons.eco_outlined,
            title: chronicTitle,
            description: chronicDesc,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: ClinicColors.deepTealHeading,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 11),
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
                    size: 16,
                    color: ClinicColors.whatsappGreen,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Chat on WhatsApp',
                    style: ClinicTheme.body(
                      size: 13,
                      weight: FontWeight.w700,
                      color: ClinicColors.deepTealHeading,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(Icons.arrow_forward_rounded, size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _complaintBox({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: const Color(0xFFA7F0E4)),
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
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: ClinicTheme.body(
                    size: 11,
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.38,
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
