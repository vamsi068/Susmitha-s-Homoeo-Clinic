import 'package:material_ui/material_ui.dart';

import '../models/clinic_models.dart';
import '../services/supabase_service.dart';
import '../theme/clinic_theme.dart';
import '../widgets/clinic_image.dart';
import '../widgets/clinic_shell.dart';
import '../widgets/common_sections.dart';

/// Pin-to-pin Book Appointment Page matching mockup Image 1.
/// Submits appointments to Supabase `public.appointments` and opens WhatsApp.
class BookAppointmentPage extends StatefulWidget {
  const BookAppointmentPage({
    super.key,
    required this.data,
    required this.service,
    required this.onNavigate,
    this.initialProblem,
  });

  final ClinicDataBundle data;
  final SupabaseClinicService service;
  final void Function(ClinicRoute route, {String? prefillProblem}) onNavigate;
  final String? initialProblem;

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _problemCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  DateTime? _selectedDate;
  String _preferredTime = 'Morning';
  String _visitType = 'Online Consultation';
  bool _submitting = false;
  String? _statusMessage;
  bool _statusIsError = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialProblem != null && widget.initialProblem!.isNotEmpty) {
      _problemCtrl.text = widget.initialProblem!;
    }
  }

  @override
  void didUpdateWidget(covariant BookAppointmentPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialProblem != null &&
        widget.initialProblem != oldWidget.initialProblem &&
        widget.initialProblem!.isNotEmpty) {
      _problemCtrl.text = widget.initialProblem!;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _problemCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  String get _dateDisplay {
    final d = _selectedDate;
    if (d == null) return '';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ClinicColors.primaryTeal,
              onPrimary: Colors.white,
              onSurface: ClinicColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _statusMessage = null;
      _statusIsError = false;
    });

    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      setState(() {
        _statusMessage = 'Please select a preferred appointment date.';
        _statusIsError = true;
      });
      return;
    }

    final age = int.tryParse(_ageCtrl.text.trim());
    if (age == null || age < 0 || age > 130) {
      setState(() {
        _statusMessage = 'Please enter a valid age between 0 and 130.';
        _statusIsError = true;
      });
      return;
    }

    final request = AppointmentRequest(
      fullName: _nameCtrl.text,
      phoneNumber: _phoneCtrl.text,
      age: age,
      healthProblem: _problemCtrl.text,
      problemDescription: _descriptionCtrl.text,
      preferredDate: _selectedDate!,
      preferredTime: _preferredTime,
      visitType: _visitType,
    );

    setState(() => _submitting = true);
    try {
      await widget.service.submitAppointment(request);

      final msg = StringBuffer()
        ..writeln("Hello ${widget.data.doctor.fullName},")
        ..writeln("I would like to confirm my appointment:")
        ..writeln("Name: ${request.fullName.trim()}")
        ..writeln("Phone: ${request.phoneNumber.trim()}")
        ..writeln("Age: ${request.age}")
        ..writeln("Health Problem: ${request.healthProblem.trim()}")
        ..writeln("Symptoms: ${request.problemDescription.trim()}")
        ..writeln("Preferred Date: ${request.formattedDate}")
        ..writeln("Preferred Time: ${request.preferredTime}")
        ..writeln("Visit Type: ${request.visitType}");

      if (!mounted) return;
      setState(() {
        _statusMessage =
            'Appointment saved to Supabase! Redirecting to WhatsApp for confirmation...';
        _statusIsError = false;
      });

      await ClinicActions.openWhatsApp(
        widget.data.settings.whatsappNumber,
        message: msg.toString(),
      );

      _formKey.currentState?.reset();
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _ageCtrl.clear();
      _problemCtrl.clear();
      _descriptionCtrl.clear();
      if (mounted) {
        setState(() {
          _selectedDate = null;
          _preferredTime = 'Morning';
          _visitType = 'Online Consultation';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Unable to save appointment: $e';
        _statusIsError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = data.page('book_appointment');
    final settings = data.settings;
    final doctor = data.doctor;
    final heroBadges = data.highlightsFor('hero_badges').take(3).toList();
    final bookingPerks = data.highlightsFor('booking_perks');
    final isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return HeroMintBackground(
      padding: EdgeInsets.symmetric(vertical: isDesktop ? 32 : 22),
      child: PageContentContainer(
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 48,
                    child: _leftColumn(
                      page,
                      settings,
                      doctor,
                      heroBadges,
                      bookingPerks,
                    ),
                  ),
                  const SizedBox(width: 28),
                  Expanded(
                    flex: 52,
                    child: _rightFormColumn(page, settings),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _leftColumn(
                    page,
                    settings,
                    doctor,
                    heroBadges,
                    bookingPerks,
                  ),
                  const SizedBox(height: 28),
                  _rightFormColumn(page, settings),
                ],
              ),
      ),
    );
  }

  ClinicDataBundle get data => widget.data;

  Widget _leftColumn(
    PageContent page,
    ClinicSettings settings,
    DoctorProfile doctor,
    List<SiteHighlight> heroBadges,
    List<SiteHighlight> bookingPerks,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Breadcrumb
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => widget.onNavigate(ClinicRoute.home),
              child: Text(
                'Home',
                style: ClinicTheme.body(size: 12.2, color: ClinicColors.textMuted),
              ),
            ),
            Text(
              '  >  ',
              style: ClinicTheme.body(size: 12.2, color: ClinicColors.textMuted),
            ),
            Text(
              'Book Appointment',
              style: ClinicTheme.body(
                size: 12.2,
                weight: FontWeight.w600,
                color: ClinicColors.deepTealHeading,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        HeroBadgePill(text: page.badgeText),
        const SizedBox(height: 12),
        Text(
          page.titleLine1,
          style: ClinicTheme.serifDisplay(
            size: 52,
            color: ClinicColors.deepTealHeading,
            height: 1.06,
          ),
        ),
        Text(
          page.titleLine2,
          style: ClinicTheme.serifDisplay(
            size: 52,
            color: ClinicColors.primaryTeal,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            page.description,
            style: ClinicTheme.body(
              size: 14.2,
              color: ClinicColors.textBody,
              height: 1.58,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 18,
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
        const SizedBox(height: 22),

        // Doctor Soft Mint Summary Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F4F0),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 1.5),
            boxShadow: ClinicTheme.subtleShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                clipBehavior: Clip.antiAlias,
                child: ClinicImage(
                  source: doctor.portraitUrl,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.fullName,
                      style: ClinicTheme.serifDisplay(
                        size: 20,
                        color: ClinicColors.deepTealHeading,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      doctor.qualifications,
                      style: ClinicTheme.body(
                        size: 12.8,
                        weight: FontWeight.w600,
                        color: ClinicColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ClinicColors.primaryTeal,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        doctor.roleTitle,
                        style: ClinicTheme.body(
                          size: 11.2,
                          weight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '“ ${doctor.badgeText} ”',
                            style: ClinicTheme.body(
                              size: 11.6,
                              color: ClinicColors.textBody,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: ClinicColors.primaryTeal,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 3 Booking Perks Row
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            for (final perk in bookingPerks)
              MiniFeatureItem(
                iconKey: perk.iconKey,
                title: perk.title,
                subtitle: perk.subtitle,
              ),
          ],
        ),
        const SizedBox(height: 22),

        // Bottom Split: Clinic Timings Card + Dark Teal Call/WhatsApp Card
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 460;
            final timingsCard = Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ClinicColors.pureWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ClinicColors.borderLight),
                boxShadow: ClinicTheme.subtleShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 18,
                        color: ClinicColors.primaryTeal,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Clinic Timings',
                        style: ClinicTheme.body(
                          size: 14,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _timingLine(Icons.calendar_today_outlined, settings.daysOpen),
                  const SizedBox(height: 5),
                  _timingLine(Icons.wb_sunny_outlined,
                      'Morning  : ${settings.morningHours}'),
                  const SizedBox(height: 5),
                  _timingLine(Icons.nights_stay_outlined,
                      'Evening  : ${settings.eveningHours}'),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: ClinicColors.closedRedBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.close_rounded,
                          size: 14,
                          color: ClinicColors.closedRedText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          settings.closedDay,
                          style: ClinicTheme.body(
                            size: 12,
                            weight: FontWeight.w600,
                            color: ClinicColors.closedRedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );

            final contactCard = Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ClinicColors.footerTeal,
                borderRadius: BorderRadius.circular(14),
                boxShadow: ClinicTheme.subtleShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () =>
                        ClinicActions.openWhatsApp(settings.whatsappNumber),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: ClinicColors.whatsappGreen,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chat_rounded,
                            color: Colors.white,
                            size: 18,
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
                                size: 19,
                                weight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () => ClinicActions.sendEmail(settings.email),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.mail_outline_rounded,
                          color: Color(0xFF9BE6DA),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            settings.email,
                            style: ClinicTheme.body(
                              size: 12.2,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );

            if (sideBySide) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 48, child: timingsCard),
                    const SizedBox(width: 14),
                    Expanded(flex: 52, child: contactCard),
                  ],
                ),
              );
            }
            return Column(
              children: [
                timingsCard,
                const SizedBox(height: 12),
                contactCard,
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _timingLine(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 13.5, color: ClinicColors.primaryTeal),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: ClinicTheme.body(size: 11.8, color: ClinicColors.textDark),
          ),
        ),
      ],
    );
  }

  Widget _rightFormColumn(PageContent page, ClinicSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          decoration: BoxDecoration(
            color: ClinicColors.pureWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ClinicColors.borderLight),
            boxShadow: ClinicTheme.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Teal Gradient Form Header Banner with Curved Bottom Accent
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF147E73), Color(0xFF42ABA0)],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month_outlined,
                        color: ClinicColors.primaryTeal,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            page.extraText(
                                'form_heading', 'Book an Appointment'),
                            style: ClinicTheme.serifDisplay(
                              size: 26,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            page.extraText(
                              'form_subheading',
                              'Visit us in clinic or consult online.',
                            ),
                            style: ClinicTheme.body(
                              size: 13,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Form Body
              Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Row 1: Full Name & Phone Number
                      _twoColumnRow(
                        left: _labeledField(
                          label: 'Full Name',
                          required: true,
                          child: TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Enter your name',
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: ClinicColors.primaryTeal,
                                size: 19,
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().length < 2)
                                    ? 'Enter your full name'
                                    : null,
                          ),
                        ),
                        right: _labeledField(
                          label: 'Phone Number',
                          required: true,
                          child: TextFormField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              hintText: 'Enter WhatsApp number',
                              prefixIcon: Icon(
                                Icons.call_outlined,
                                color: ClinicColors.primaryTeal,
                                size: 19,
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().length < 8)
                                    ? 'Enter a valid WhatsApp number'
                                    : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Row 2: Age & Health Problem
                      _twoColumnRow(
                        left: _labeledField(
                          label: 'Age',
                          required: true,
                          child: TextFormField(
                            controller: _ageCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: 'Enter your age',
                              prefixIcon: Icon(
                                Icons.badge_outlined,
                                color: ClinicColors.primaryTeal,
                                size: 19,
                              ),
                            ),
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              if (n == null || n < 0 || n > 130) {
                                return 'Enter a valid age';
                              }
                              return null;
                            },
                          ),
                        ),
                        right: _labeledField(
                          label: 'Health Problem',
                          required: true,
                          child: TextFormField(
                            controller: _problemCtrl,
                            decoration: const InputDecoration(
                              hintText: 'e.g. Skin Allergy, Joint Pain...',
                              prefixIcon: Icon(
                                Icons.medical_information_outlined,
                                color: ClinicColors.primaryTeal,
                                size: 19,
                              ),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().length < 2)
                                    ? 'Enter your health problem'
                                    : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Row 3: Describe Your Problem
                      _labeledField(
                        label: 'Describe Your Problem',
                        required: true,
                        child: TextFormField(
                          controller: _descriptionCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText:
                                'Briefly describe your symptoms / health concern...',
                            alignLabelWithHint: true,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 36),
                              child: Icon(
                                Icons.notes_rounded,
                                color: ClinicColors.primaryTeal,
                                size: 19,
                              ),
                            ),
                          ),
                          validator: (v) => (v == null || v.trim().length < 3)
                              ? 'Please briefly describe your symptoms'
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Row 4: Preferred Date & Preferred Time (Morning / Evening toggle)
                      _twoColumnRow(
                        left: _labeledField(
                          label: 'Preferred Date',
                          required: true,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                prefixIcon: Icon(
                                  Icons.calendar_today_outlined,
                                  color: ClinicColors.primaryTeal,
                                  size: 18,
                                ),
                                suffixIcon: Icon(
                                  Icons.event_rounded,
                                  color: ClinicColors.textMuted,
                                  size: 18,
                                ),
                              ),
                              child: Text(
                                _selectedDate == null
                                    ? 'Select date'
                                    : _dateDisplay,
                                style: ClinicTheme.body(
                                  size: 13.5,
                                  color: _selectedDate == null
                                      ? const Color(0xFF8AA09D)
                                      : ClinicColors.textDark,
                                ),
                              ),
                            ),
                          ),
                        ),
                        right: _labeledField(
                          label: 'Preferred Time',
                          required: true,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: ClinicColors.pureWhite,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: ClinicColors.inputBorder),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _timePill(
                                    label: 'Morning',
                                    icon: Icons.wb_sunny_outlined,
                                    selected: _preferredTime == 'Morning',
                                    onTap: () => setState(
                                        () => _preferredTime = 'Morning'),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: _timePill(
                                    label: 'Evening',
                                    icon: Icons.nights_stay_outlined,
                                    selected: _preferredTime == 'Evening',
                                    onTap: () => setState(
                                        () => _preferredTime = 'Evening'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Row 5: Visit Type Selector Cards
                      _labeledField(
                        label: 'Visit Type',
                        required: true,
                        child: Row(
                          children: [
                            Expanded(
                              child: _visitTypeCard(
                                title: 'Online Consultation',
                                subtitle: 'From Anywhere',
                                icon: Icons.videocam_outlined,
                                selected: _visitType == 'Online Consultation',
                                onTap: () => setState(() =>
                                    _visitType = 'Online Consultation'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _visitTypeCard(
                                title: 'Clinic Visit',
                                subtitle: "At ${settings.clinicNameLine1} Clinic",
                                icon: Icons.local_hospital_outlined,
                                selected: _visitType == 'Clinic Visit',
                                onTap: () =>
                                    setState(() => _visitType = 'Clinic Visit'),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (_statusMessage != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _statusIsError
                                ? ClinicColors.closedRedBg
                                : ClinicColors.softMintBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _statusIsError
                                  ? ClinicColors.closedRedText
                                      .withValues(alpha: 0.4)
                                  : ClinicColors.primaryTeal
                                      .withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            _statusMessage!,
                            style: ClinicTheme.body(
                              size: 12.6,
                              weight: FontWeight.w600,
                              color: _statusIsError
                                  ? ClinicColors.closedRedText
                                  : ClinicColors.deepTealHeading,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // Submit on WhatsApp Green Gradient Button
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              ClinicColors.whatsappGreenDark,
                              ClinicColors.whatsappGreen,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: ClinicColors.whatsappGreen
                                  .withValues(alpha: 0.3),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: _submitting ? null : _handleSubmit,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (_submitting)
                                    const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.chat_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _submitting
                                        ? 'Saving Appointment...'
                                        : 'Submit on WhatsApp',
                                    style: ClinicTheme.body(
                                      size: 16,
                                      weight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (!_submitting) ...[
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: ClinicColors.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              page.extraText(
                                'redirect_note',
                                'You will be redirected to WhatsApp to confirm your appointment.',
                              ),
                              style: ClinicTheme.body(
                                size: 11.6,
                                color: ClinicColors.textMuted,
                              ),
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
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: ClinicColors.primaryTeal.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.developer_board_rounded,
                size: 15,
                color: ClinicColors.primaryTeal,
              ),
              const SizedBox(width: 6),
              Text(
                settings.developerCredit,
                style: ClinicTheme.body(
                  size: 11.6,
                  weight: FontWeight.w600,
                  color: ClinicColors.deepTealHeading,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _twoColumnRow({required Widget left, required Widget right}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 460) {
          return Column(
            children: [
              left,
              const SizedBox(height: 14),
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
      },
    );
  }

  Widget _labeledField({
    required String label,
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
                  size: 13,
                  weight: FontWeight.w600,
                  color: ClinicColors.textDark,
                ),
              ),
              if (required)
                TextSpan(
                  text: ' *',
                  style: ClinicTheme.body(
                    size: 13,
                    weight: FontWeight.w700,
                    color: ClinicColors.closedRedText,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _timePill({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? ClinicColors.primaryTeal : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : ClinicColors.textBody,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: ClinicTheme.body(
                size: 13,
                weight: FontWeight.w600,
                color: selected ? Colors.white : ClinicColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _visitTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFDFF3EE) : ClinicColors.pureWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? ClinicColors.primaryTeal : ClinicColors.inputBorder,
            width: selected ? 1.6 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  size: 24,
                  color: selected
                      ? ClinicColors.primaryTeal
                      : ClinicColors.textMuted,
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected
                      ? ClinicColors.primaryTeal
                      : const Color(0xFFC0D1CD),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: ClinicTheme.body(
                size: 13.5,
                weight: FontWeight.w700,
                color: ClinicColors.deepTealHeading,
              ),
            ),
            Text(
              subtitle,
              style: ClinicTheme.body(
                size: 11.4,
                color: ClinicColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
