import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../services/supabase_service.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_image.dart';
import '../widgets/clinic_logo.dart';
import '../widgets/clinic_map_view.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Pin-to-pin Contact Page matching mockup Image 2.
/// Submits enquiries directly into Supabase `public.contact_messages`.
class ContactPage extends StatefulWidget {
  const ContactPage({
    super.key,
    required this.data,
    required this.service,
    required this.onNavigate,
  });

  final ClinicDataBundle data;
  final SupabaseClinicService service;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  String? _selectedTreatment;
  bool _agreed = true;
  bool _submitting = false;
  String? _feedback;
  bool _feedbackError = false;

  @override
  void initState() {
    super.initState();
    if (widget.data.treatments.isNotEmpty) {
      _selectedTreatment = widget.data.treatments.first.title;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitContactForm() async {
    setState(() {
      _feedback = null;
      _feedbackError = false;
    });
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      setState(() {
        _feedback = 'Please agree to be contacted regarding your enquiry.';
        _feedbackError = true;
      });
      return;
    }

    setState(() => _submitting = true);
    try {
      await widget.service.submitContactMessage(
        ContactMessageRequest(
          fullName: _nameCtrl.text,
          phoneNumber: _phoneCtrl.text,
          email: _emailCtrl.text,
          treatmentCategory: _selectedTreatment ?? '',
          message: _messageCtrl.text,
          agreedToContact: _agreed,
        ),
      );
      if (!mounted) return;
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _emailCtrl.clear();
      _messageCtrl.clear();
      setState(() {
        _feedback =
            'Thank you! Your message has been saved. Dr. Susmitha\'s clinic will get back to you shortly.';
        _feedbackError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _feedback = 'Could not send message: $e';
        _feedbackError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.data.page('contact');
    final settings = widget.data.settings;
    final doctor = widget.data.doctor;
    final onlineFeatures = widget.data.highlightsFor('online_consult_features');
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. CONTACT HERO
        HeroMintBackground(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 28 : 22),
          child: PageContentContainer(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 52, child: _heroLeft(page)),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 48,
                        child: Center(child: _heroDoctorArch(doctor)),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heroLeft(page),
                      const SizedBox(height: 22),
                      Center(child: _heroDoctorArch(doctor)),
                    ],
                  ),
          ),
        ),

        // 2. MAIN CONTENT SECTION
        Container(
          color: ClinicColors.pureWhite,
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: PageContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 4 Contact Info Cards Row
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
                        SizedBox(
                          width: cardW,
                          child: _contactInfoCard(
                            icon: Icons.call_rounded,
                            iconBg: const Color(0xFF1A8C80),
                            iconColor: Colors.white,
                            title: 'Call Us',
                            primaryText: settings.phone,
                            subtitle:
                                '${settings.daysShort}: ${settings.morningHours},\n${settings.eveningHours}',
                            actionLabel: 'Call Now',
                            onTap: () =>
                                ClinicActions.callPhone(settings.phone),
                          ),
                        ),
                        SizedBox(
                          width: cardW,
                          child: _contactInfoCard(
                            icon: Icons.chat_rounded,
                            iconBg: ClinicColors.whatsappGreen,
                            iconColor: Colors.white,
                            title: 'WhatsApp',
                            primaryText: settings.phone,
                            subtitle:
                                'Chat with us for quick enquiry\n& appointments',
                            actionLabel: 'Chat on WhatsApp',
                            onTap: () => ClinicActions.openWhatsApp(
                                settings.whatsappNumber),
                          ),
                        ),
                        SizedBox(
                          width: cardW,
                          child: _contactInfoCard(
                            icon: Icons.mail_outline_rounded,
                            iconBg: const Color(0xFFE5F4F0),
                            iconColor: ClinicColors.primaryTeal,
                            title: 'Email Us',
                            primaryText: settings.email,
                            primaryFontSize: 13.5,
                            subtitle: 'Send your queries anytime',
                            actionLabel: 'Write an Email',
                            onTap: () =>
                                ClinicActions.sendEmail(settings.email),
                          ),
                        ),
                        SizedBox(
                          width: cardW,
                          child: _timingsInfoCard(settings),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 26),

                // Middle Split: Send Us a Message Form + Teal Book Appointment Card
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 60, child: _messageFormCard(page, true)),
                      const SizedBox(width: 22),
                      Expanded(
                        flex: 40,
                        child: BookAppointmentTealCard(
                          settings: settings,
                          showPrivacyNote: true,
                          bottomImageUrl: settings.globulesImageUrl,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _messageFormCard(page, false),
                      const SizedBox(height: 20),
                      BookAppointmentTealCard(
                        settings: settings,
                        showPrivacyNote: true,
                        bottomImageUrl: settings.globulesImageUrl,
                      ),
                    ],
                  ),

                const SizedBox(height: 26),

                // Bottom Split: Map Card + Online Consultation Card
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 56,
                        child: SizedBox(
                          height: 340,
                          child: _clinicMapCard(settings),
                        ),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        flex: 44,
                        child: _onlineConsultCard(
                            page, settings, onlineFeatures),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      SizedBox(height: 310, child: _clinicMapCard(settings)),
                      const SizedBox(height: 20),
                      _onlineConsultCard(page, settings, onlineFeatures),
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
    final line2Parts = page.titleLine2.split(' ');
    final lastWord = line2Parts.isNotEmpty ? line2Parts.last : 'Heal';
    final prefixWords = line2Parts.length > 1
        ? '${line2Parts.sublist(0, line2Parts.length - 1).join(' ')} '
        : '';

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
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: prefixWords,
                style: ClinicTheme.serifDisplay(
                  size: 50,
                  color: ClinicColors.deepTealHeading,
                  height: 1.08,
                ),
              ),
              TextSpan(
                text: lastWord,
                style: ClinicTheme.serifDisplay(
                  size: 50,
                  fontStyle: FontStyle.italic,
                  color: ClinicColors.primaryTeal,
                  height: 1.08,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Text(
            page.description,
            style: ClinicTheme.body(
              size: 14.2,
              color: ClinicColors.textBody,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => widget.onNavigate(ClinicRoute.home),
              child: Text(
                'Home',
                style:
                    ClinicTheme.body(size: 12.2, color: ClinicColors.textMuted),
              ),
            ),
            Text(
              '  >  ',
              style: ClinicTheme.body(size: 12.2, color: ClinicColors.textMuted),
            ),
            Text(
              'Contact',
              style: ClinicTheme.body(
                size: 12.2,
                weight: FontWeight.w600,
                color: ClinicColors.deepTealHeading,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroDoctorArch(DoctorProfile doctor) {
    return SizedBox(
      width: 420,
      height: 290,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: 310,
            height: 270,
            decoration: BoxDecoration(
              color: const Color(0xFFD6EFE9),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(160),
                topRight: Radius.circular(160),
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: ClinicTheme.cardShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: ClinicImage(
              source: doctor.portraitUrl,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          Positioned(
            right: 8,
            bottom: 36,
            child: Container(
              width: 112,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                boxShadow: ClinicTheme.cardShadow,
                border: Border.all(color: ClinicColors.borderLight),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SmallLotusIcon(size: 24, color: Color(0xFF5FC3B6)),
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
                  const SizedBox(height: 3),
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
        ],
      ),
    );
  }

  Widget _contactInfoCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String primaryText,
    double primaryFontSize = 18,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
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
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ClinicTheme.body(
                    size: 13.5,
                    weight: FontWeight.w700,
                    color: ClinicColors.deepTealHeading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  primaryText,
                  style: ClinicTheme.body(
                    size: primaryFontSize,
                    weight: FontWeight.w800,
                    color: ClinicColors.deepTealHeading,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: ClinicTheme.body(
                    size: 11.4,
                    color: ClinicColors.textMuted,
                    height: 1.38,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: onTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          actionLabel,
                          style: ClinicTheme.body(
                            size: 12,
                            weight: FontWeight.w700,
                            color: ClinicColors.primaryTeal,
                          ),
                          overflow: TextOverflow.ellipsis,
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

  Widget _timingsInfoCard(ClinicSettings settings) {
    return Container(
      padding: const EdgeInsets.all(18),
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
              color: Color(0xFFE5F4F0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.access_time_rounded,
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
                  'Clinic Timings',
                  style: ClinicTheme.body(
                    size: 13.5,
                    weight: FontWeight.w700,
                    color: ClinicColors.deepTealHeading,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${settings.daysShort}\n${settings.morningHours}\n${settings.eveningHours}',
                  style: ClinicTheme.body(
                    size: 11.6,
                    weight: FontWeight.w600,
                    color: ClinicColors.textDark,
                    height: 1.4,
                  ),
                ),
                Text(
                  settings.closedDay,
                  style: ClinicTheme.body(
                    size: 11.2,
                    color: ClinicColors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: ClinicColors.softMintBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.videocam_outlined,
                        size: 12,
                        color: ClinicColors.primaryTeal,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Online Consultation Available',
                          style: ClinicTheme.body(
                            size: 10.2,
                            weight: FontWeight.w600,
                            color: ClinicColors.primaryTeal,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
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

  Widget _messageFormCard(PageContent page, bool twoColumns) {
    final treatmentOptions =
        widget.data.treatments.map((t) => t.title).toList();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.cardShadow,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              page.extraText('form_heading', 'Send Us a Message'),
              style: ClinicTheme.serifDisplay(
                size: 26,
                color: ClinicColors.deepTealHeading,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              page.extraText(
                'form_subheading',
                'Fill the form and we will get back to you shortly.',
              ),
              style: ClinicTheme.body(size: 13.2, color: ClinicColors.textBody),
            ),
            const SizedBox(height: 18),
            _twoCol(
              twoColumns,
              _fieldBox(
                'Your Name',
                required: true,
                child: TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter your full name',
                  ),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Please enter your name'
                      : null,
                ),
              ),
              _fieldBox(
                'Phone Number',
                required: true,
                child: TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: 'Enter your phone number',
                  ),
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'Please enter a valid phone number'
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _twoCol(
              twoColumns,
              _fieldBox(
                'Email Address',
                child: TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Enter your email address',
                  ),
                ),
              ),
              _fieldBox(
                'Select Treatment',
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedTreatment,
                  isExpanded: true,
                  items: [
                    for (final title in treatmentOptions)
                      DropdownMenuItem(
                        value: title,
                        child: Text(
                          title,
                          style: ClinicTheme.body(
                            size: 13.5,
                            color: ClinicColors.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (val) => setState(() => _selectedTreatment = val),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _fieldBox(
              'Your Message',
              required: true,
              child: TextFormField(
                controller: _messageCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Write your health concern or message here...',
                ),
                validator: (v) => (v == null || v.trim().length < 3)
                    ? 'Please enter your message'
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: _agreed,
                  activeColor: ClinicColors.primaryTeal,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                ),
                Expanded(
                  child: Text(
                    'I agree to be contacted regarding my enquiry.',
                    style: ClinicTheme.body(
                      size: 12.4,
                      color: ClinicColors.textBody,
                    ),
                  ),
                ),
              ],
            ),
            if (_feedback != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _feedbackError
                      ? ClinicColors.closedRedBg
                      : ClinicColors.softMintBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _feedback!,
                  style: ClinicTheme.body(
                    size: 12.5,
                    weight: FontWeight.w600,
                    color: _feedbackError
                        ? ClinicColors.closedRedText
                        : ClinicColors.deepTealHeading,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ClinicColors.primaryTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                onPressed: _submitting ? null : _submitContactForm,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_submitting)
                      const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      const Icon(Icons.send_rounded, size: 17),
                    const SizedBox(width: 8),
                    Text(
                      _submitting ? 'Sending...' : 'Send Message',
                      style: ClinicTheme.body(
                        size: 14.5,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    if (!_submitting) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 16),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _clinicMapCard(ClinicSettings settings) {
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
          // Live Interactive Google Map (Web) / Live OSM Tile Map (Desktop/Mobile)
          Expanded(
            child: ClinicInteractiveMap(
              latitude: settings.mapLatitude,
              longitude: settings.mapLongitude,
              zoom: settings.mapZoom,
              clinicName: settings.clinicName,
              fallbackImageUrl: settings.mapImageUrl,
            ),
          ),

          // Bottom Dark Teal Address + Get Directions Bar (always clickable)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  ClinicColors.deepTealHeading,
                  ClinicColors.primaryTeal,
                ],
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Visit Our Clinic',
                        style: ClinicTheme.body(
                          size: 13.5,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        settings.address,
                        style: ClinicTheme.body(
                          size: 11.2,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: ClinicColors.deepTealHeading,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () =>
                      ClinicActions.openUrl(settings.mapDirectionsUrl),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Get Directions',
                        style: ClinicTheme.body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 14),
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

  Widget _onlineConsultCard(
    PageContent page,
    ClinicSettings settings,
    List<SiteHighlight> features,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: ClinicColors.pureWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.borderLight),
        boxShadow: ClinicTheme.cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 65,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  page.extraText('online_heading', 'Online Consultation'),
                  style: ClinicTheme.serifDisplay(
                    size: 24,
                    color: ClinicColors.deepTealHeading,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  page.extraText(
                    'online_subheading',
                    'Care from anywhere, at your comfort.',
                  ),
                  style:
                      ClinicTheme.body(size: 12.6, color: ClinicColors.textBody),
                ),
                const SizedBox(height: 14),
                for (final f in features) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        clinicIconFromKey(f.iconKey),
                        size: 18,
                        color: ClinicColors.primaryTeal,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.title,
                              style: ClinicTheme.body(
                                size: 12.8,
                                weight: FontWeight.w700,
                                color: ClinicColors.textDark,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              f.subtitle,
                              style: ClinicTheme.body(
                                size: 11.2,
                                color: ClinicColors.textMuted,
                                height: 1.32,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ClinicColors.deepTealHeading,
                    side: const BorderSide(color: ClinicColors.primaryTeal),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () =>
                      widget.onNavigate(ClinicRoute.bookAppointment),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'Book Online Consultation',
                          style: ClinicTheme.body(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: ClinicColors.deepTealHeading,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 35,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 1,
                child: ClinicImage(
                  source: settings.bottlesTrioImageUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoCol(bool twoColumns, Widget left, Widget right) {
    if (!twoColumns) {
      return Column(
        children: [
          left,
          const SizedBox(height: 12),
          right,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 14),
        Expanded(child: right),
      ],
    );
  }

  Widget _fieldBox(
    String label, {
    required Widget child,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: label,
                style: ClinicTheme.body(
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: ClinicColors.textDark,
                ),
              ),
              if (required)
                TextSpan(
                  text: ' *',
                  style: ClinicTheme.body(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: ClinicColors.closedRedText,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        child,
      ],
    );
  }
}
