import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Dedicated Clinic Timings Page driven entirely from Supabase `clinic_timings`
/// and `clinic_settings`, sharing the identical Header & Footer.
class TimingsPage extends StatelessWidget {
  const TimingsPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  @override
  Widget build(BuildContext context) {
    final page = data.page('timings');
    final settings = data.settings;
    final timings = data.timings;
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 34 : 22),
          child: PageContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroBadgePill(text: page.badgeText),
                const SizedBox(height: 14),
                Text(
                  page.titleLine1,
                  style: ClinicTheme.serifDisplay(
                    size: 48,
                    color: ClinicColors.deepTealHeading,
                    height: 1.08,
                  ),
                ),
                Text(
                  page.titleLine2,
                  style: ClinicTheme.serifDisplay(
                    size: 48,
                    color: ClinicColors.primaryTeal,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    page.description,
                    style: ClinicTheme.body(
                      size: 14.5,
                      color: ClinicColors.textBody,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 64, child: _scheduleTable(timings)),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 36,
                        child: BookAppointmentTealCard(
                          settings: settings,
                          showPrivacyNote: true,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _scheduleTable(timings),
                      const SizedBox(height: 24),
                      BookAppointmentTealCard(
                        settings: settings,
                        showPrivacyNote: true,
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _scheduleTable(List<ClinicTiming> timings) {
    return Container(
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: ClinicColors.footerTeal,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Weekly Consultation Schedule',
                  style: ClinicTheme.serifDisplay(
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < timings.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
              decoration: BoxDecoration(
                color: !timings[i].isOpen
                    ? ClinicColors.closedRedBg.withValues(alpha: 0.65)
                    : (i.isEven
                        ? ClinicColors.pureWhite
                        : ClinicColors.heroMintBottom),
                border: Border(
                  bottom: BorderSide(
                    color: i == timings.length - 1
                        ? Colors.transparent
                        : ClinicColors.borderLight,
                  ),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      timings[i].dayName,
                      style: ClinicTheme.body(
                        size: 14.5,
                        weight: FontWeight.w700,
                        color: timings[i].isOpen
                            ? ClinicColors.deepTealHeading
                            : ClinicColors.closedRedText,
                      ),
                    ),
                  ),
                  if (timings[i].isOpen) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wb_sunny_outlined,
                            size: 15, color: ClinicColors.primaryTeal),
                        const SizedBox(width: 6),
                        Text(
                          'Morning: ${timings[i].morningSlot}',
                          style: ClinicTheme.body(
                            size: 13,
                            color: ClinicColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.nights_stay_outlined,
                            size: 15, color: ClinicColors.primaryTeal),
                        const SizedBox(width: 6),
                        Text(
                          'Evening: ${timings[i].eveningSlot}',
                          style: ClinicTheme.body(
                            size: 13,
                            color: ClinicColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ] else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ClinicColors.closedRedBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Closed — ${timings[i].notes}',
                        style: ClinicTheme.body(
                          size: 12.5,
                          weight: FontWeight.w600,
                          color: ClinicColors.closedRedText,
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
