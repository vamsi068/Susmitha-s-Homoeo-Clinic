import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/clinic_models.dart';
import '../theme/clinic_theme.dart';
import 'clinic_logo.dart';

/// All navigable routes in Susmitha's Homoeo Clinic.
enum ClinicRoute {
  home,
  aboutDoctor,
  treatments,
  whyHomoeopathy,
  timings,
  contact,
  bookAppointment,
}

/// Helper to launch WhatsApp, Phone, Email, or Google Maps cleanly.
class ClinicActions {
  ClinicActions._();

  static Future<void> openWhatsApp(
    String whatsappNumber, {
    String? message,
  }) async {
    final cleanNumber = whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final encoded = message != null && message.isNotEmpty
        ? '?text=${Uri.encodeComponent(message)}'
        : '';
    final uri = Uri.parse('https://wa.me/$cleanNumber$encoded');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<void> callPhone(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    await launchUrl(Uri.parse('tel:$clean'));
  }

  static Future<void> sendEmail(String email, {String? subject}) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: subject != null ? {'subject': subject} : null,
    );
    await launchUrl(uri);
  }

  static Future<void> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

/// Persistent shell guaranteeing the EXACT SAME Header & Footer across every page.
class ClinicPageShell extends StatefulWidget {
  const ClinicPageShell({
    super.key,
    required this.data,
    required this.activeRoute,
    required this.onNavigate,
    required this.body,
  });

  final ClinicDataBundle data;
  final ClinicRoute activeRoute;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;
  final Widget body;

  @override
  State<ClinicPageShell> createState() => _ClinicPageShellState();
}

class _ClinicPageShellState extends State<ClinicPageShell> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant ClinicPageShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeRoute != widget.activeRoute &&
        _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1020;

    return Scaffold(
      backgroundColor: ClinicColors.pureWhite,
      endDrawer: isDesktop ? null : _buildMobileDrawer(context),
      body: Column(
        children: [
          _ClinicHeader(
            settings: widget.data.settings,
            activeRoute: widget.activeRoute,
            isDesktop: isDesktop,
            onNavigate: (r) => widget.onNavigate(r),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  widget.body,
                  _ClinicFooter(
                    data: widget.data,
                    activeRoute: widget.activeRoute,
                    onNavigate: widget.onNavigate,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDrawer(BuildContext context) {
    final items = <(String, ClinicRoute)>[
      ('Home', ClinicRoute.home),
      ('About Doctor', ClinicRoute.aboutDoctor),
      ('Treatments', ClinicRoute.treatments),
      ('Why Homoeopathy', ClinicRoute.whyHomoeopathy),
      ('Timings', ClinicRoute.timings),
      ('Contact', ClinicRoute.contact),
    ];

    return Drawer(
      backgroundColor: ClinicColors.pureWhite,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: ClinicColors.heroMintTop,
              padding: const EdgeInsets.all(20),
              child: ClinicBrandLogo(
                line1: widget.data.settings.clinicNameLine1,
                line2: widget.data.settings.clinicNameLine2,
                tagline: widget.data.settings.logoTagline,
                compact: true,
              ),
            ),
            const SizedBox(height: 8),
            for (final (label, route) in items)
              ListTile(
                title: Text(
                  label,
                  style: ClinicTheme.body(
                    size: 15,
                    weight: widget.activeRoute == route
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: widget.activeRoute == route
                        ? ClinicColors.primaryTeal
                        : ClinicColors.textDark,
                  ),
                ),
                selected: widget.activeRoute == route,
                selectedTileColor: ClinicColors.softMintBg,
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onNavigate(route);
                },
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: _BookAppointmentCtaButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onNavigate(ClinicRoute.bookAppointment);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClinicHeader extends StatelessWidget {
  const _ClinicHeader({
    required this.settings,
    required this.activeRoute,
    required this.isDesktop,
    required this.onNavigate,
  });

  final ClinicSettings settings;
  final ClinicRoute activeRoute;
  final bool isDesktop;
  final ValueChanged<ClinicRoute> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ClinicColors.pureWhite,
      elevation: 1.5,
      shadowColor: const Color(0xFF0B4F4A).withValues(alpha: 0.08),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Top Dark Teal Announcement Bar
          Container(
            width: double.infinity,
            color: ClinicColors.topBarTeal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: ClinicTheme.maxContentWidth),
                child: Wrap(
                  alignment: isDesktop
                      ? WrapAlignment.spaceBetween
                      : WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 22,
                  runSpacing: 6,
                  children: [
                    _TopBarItem(
                      icon: Icons.location_on_outlined,
                      text: settings.topBarTagline,
                    ),
                    InkWell(
                      onTap: () => ClinicActions.sendEmail(settings.email),
                      child: _TopBarItem(
                        icon: Icons.mail_outline_rounded,
                        text: settings.email,
                      ),
                    ),
                    InkWell(
                      onTap: () =>
                          ClinicActions.openWhatsApp(settings.whatsappNumber),
                      child: _TopBarItem(
                        icon: Icons.chat_bubble_outline_rounded,
                        text: settings.phone,
                      ),
                    ),
                    _TopBarItem(
                      icon: Icons.access_time_rounded,
                      text: settings.timingsShort,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Main White Navigation Bar
          Container(
            width: double.infinity,
            color: ClinicColors.pureWhite,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: ClinicTheme.maxContentWidth),
                child: Row(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => onNavigate(ClinicRoute.home),
                      child: ClinicBrandLogo(
                        line1: settings.clinicNameLine1,
                        line2: settings.clinicNameLine2,
                        tagline: settings.logoTagline,
                        compact: !isDesktop,
                      ),
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _NavLink(
                                  label: 'Home',
                                  active: activeRoute == ClinicRoute.home,
                                  onTap: () => onNavigate(ClinicRoute.home),
                                ),
                                _NavLink(
                                  label: 'About Doctor',
                                  active:
                                      activeRoute == ClinicRoute.aboutDoctor,
                                  onTap: () =>
                                      onNavigate(ClinicRoute.aboutDoctor),
                                ),
                                _NavLink(
                                  label: 'Treatments',
                                  active: activeRoute == ClinicRoute.treatments,
                                  onTap: () =>
                                      onNavigate(ClinicRoute.treatments),
                                ),
                                _NavLink(
                                  label: 'Why Homoeopathy',
                                  active:
                                      activeRoute == ClinicRoute.whyHomoeopathy,
                                  onTap: () =>
                                      onNavigate(ClinicRoute.whyHomoeopathy),
                                ),
                                _NavLink(
                                  label: 'Timings',
                                  active: activeRoute == ClinicRoute.timings,
                                  onTap: () => onNavigate(ClinicRoute.timings),
                                ),
                                _NavLink(
                                  label: 'Contact',
                                  active: activeRoute == ClinicRoute.contact,
                                  onTap: () => onNavigate(ClinicRoute.contact),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _BookAppointmentCtaButton(
                        isActive: activeRoute == ClinicRoute.bookAppointment,
                        onPressed: () =>
                            onNavigate(ClinicRoute.bookAppointment),
                      ),
                    ] else ...[
                      const Spacer(),
                      Builder(
                        builder: (ctx) => IconButton(
                          icon: const Icon(
                            Icons.menu_rounded,
                            color: ClinicColors.deepTealHeading,
                            size: 28,
                          ),
                          onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBarItem extends StatelessWidget {
  const _TopBarItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5, color: const Color(0xFFB5E6DE)),
        const SizedBox(width: 6),
        Text(
          text,
          style: ClinicTheme.body(
            size: 11.8,
            weight: FontWeight.w500,
            color: ClinicColors.pureWhite,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.active || _hovering;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: ClinicTheme.body(
                  size: 13.5,
                  weight: widget.active ? FontWeight.w700 : FontWeight.w500,
                  color: highlighted
                      ? ClinicColors.primaryTeal
                      : ClinicColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 2.2,
                width: widget.active ? 34 : (_hovering ? 20 : 0),
                decoration: BoxDecoration(
                  color: ClinicColors.primaryTeal,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookAppointmentCtaButton extends StatelessWidget {
  const _BookAppointmentCtaButton({
    required this.onPressed,
    this.isActive = false,
  });

  final VoidCallback onPressed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? const [ClinicColors.deepTealHeading, ClinicColors.primaryTeal]
              : const [ClinicColors.primaryTeal, ClinicColors.primaryTealLight],
        ),
        borderRadius: BorderRadius.circular(26),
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
          borderRadius: BorderRadius.circular(26),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Book Appointment',
                  style: ClinicTheme.body(
                    size: 13.2,
                    weight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Unified Deep Teal Footer — IDENTICAL across every page.
class _ClinicFooter extends StatelessWidget {
  const _ClinicFooter({
    required this.data,
    required this.activeRoute,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final ClinicRoute activeRoute;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  @override
  Widget build(BuildContext context) {
    final settings = data.settings;
    final doctor = data.doctor;
    final footerTreatments =
        data.treatments.where((t) => t.showInFooter).toList();
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Main Deep Teal Footer Section
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E5E57), ClinicColors.footerTeal],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: ClinicTheme.maxContentWidth),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _brandCol(settings, doctor),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          flex: 3,
                          child: _contactCol(settings),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 2,
                          child: _quickLinksCol(),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 3,
                          child: _treatmentsCol(footerTreatments),
                        ),
                      ],
                    )
                  : Wrap(
                      spacing: 32,
                      runSpacing: 28,
                      children: [
                        SizedBox(width: 280, child: _brandCol(settings, doctor)),
                        SizedBox(width: 280, child: _contactCol(settings)),
                        SizedBox(width: 200, child: _quickLinksCol()),
                        SizedBox(
                          width: 300,
                          child: _treatmentsCol(footerTreatments),
                        ),
                      ],
                    ),
            ),
          ),
        ),

        // Bottom Copyright Strip
        Container(
          width: double.infinity,
          color: ClinicColors.footerBottomTeal,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: ClinicTheme.maxContentWidth),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  Text(
                    settings.copyrightText,
                    style: ClinicTheme.body(
                      size: 11.8,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SmallLotusIcon(
                        size: 15,
                        color: Color(0xFF7BE0D2),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        settings.developerCredit,
                        style: ClinicTheme.body(
                          size: 11.8,
                          weight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.86),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _brandCol(ClinicSettings settings, DoctorProfile doctor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClinicBrandLogo(
          line1: settings.clinicNameLine1,
          line2: settings.clinicNameLine2,
          darkMode: true,
          compact: true,
        ),
        const SizedBox(height: 12),
        Text(
          '${doctor.fullName}, ${doctor.qualifications}',
          style: ClinicTheme.body(
            size: 12.6,
            weight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          doctor.roleTitle,
          style: ClinicTheme.body(
            size: 12.2,
            color: const Color(0xFFC5EBE5),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          settings.footerTagline,
          style: ClinicTheme.body(
            size: 12.2,
            color: Colors.white.withValues(alpha: 0.82),
          ),
        ),
      ],
    );
  }

  Widget _contactCol(ClinicSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        InkWell(
          onTap: () => ClinicActions.openWhatsApp(settings.whatsappNumber),
          child: Row(
            children: [
              const Icon(Icons.chat_rounded, color: Color(0xFF8BE2D4), size: 17),
              const SizedBox(width: 10),
              Text(
                settings.phone,
                style: ClinicTheme.body(
                  size: 13.2,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 11),
        InkWell(
          onTap: () => ClinicActions.sendEmail(settings.email),
          child: Row(
            children: [
              const Icon(Icons.mail_outline_rounded,
                  color: Color(0xFF8BE2D4), size: 17),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  settings.email,
                  style: ClinicTheme.body(
                    size: 12.6,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 11),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.access_time_rounded,
                  color: Color(0xFF8BE2D4), size: 17),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                '${settings.daysShort}: ${settings.morningHours} |\n${settings.eveningHours}',
                style: ClinicTheme.body(
                  size: 12.4,
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickLinksCol() {
    final links = <(String, ClinicRoute)>[
      ('Home', ClinicRoute.home),
      ('About Doctor', ClinicRoute.aboutDoctor),
      ('Treatments', ClinicRoute.treatments),
      ('Book Appointment', ClinicRoute.bookAppointment),
      ('Why Homoeopathy', ClinicRoute.whyHomoeopathy),
      ('Timings', ClinicRoute.timings),
      ('Contact', ClinicRoute.contact),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Links',
          style: ClinicTheme.body(
            size: 13.8,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        for (final (label, route) in links)
          _FooterLinkRow(
            label: label,
            active: activeRoute == route,
            onTap: () => onNavigate(route),
          ),
      ],
    );
  }

  Widget _treatmentsCol(List<TreatmentItem> treatments) {
    final half = (treatments.length / 2).ceil();
    final left = treatments.take(half).toList();
    final right = treatments.skip(half).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Our Treatments',
          style: ClinicTheme.body(
            size: 13.8,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final t in left)
                    _FooterLinkRow(
                      label: t.shortTitle,
                      onTap: () => onNavigate(ClinicRoute.treatments),
                    ),
                ],
              ),
            ),
            if (right.isNotEmpty) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final t in right)
                      _FooterLinkRow(
                        label: t.shortTitle,
                        onTap: () => onNavigate(ClinicRoute.treatments),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _FooterLinkRow extends StatelessWidget {
  const _FooterLinkRow({
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 5),
        decoration: active
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(4),
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chevron_right_rounded,
              size: 14,
              color: const Color(0xFF8BE2D4),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: ClinicTheme.body(
                  size: 12.2,
                  weight: active ? FontWeight.w600 : FontWeight.w400,
                  color: Colors.white.withValues(alpha: active ? 1.0 : 0.86),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
