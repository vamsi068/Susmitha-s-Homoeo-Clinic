import 'package:material_ui/material_ui.dart';

import 'models/clinic_models.dart';
import 'pages/about_doctor_page.dart';
import 'pages/book_appointment_page.dart';
import 'pages/contact_page.dart';
import 'pages/home_page.dart';
import 'pages/timings_page.dart';
import 'pages/treatments_page.dart';
import 'pages/why_homoeopathy_page.dart';
import 'services/supabase_service.dart';
import 'theme/clinic_theme.dart';
import 'widgets/clinic_logo.dart';
import 'widgets/clinic_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SusmithaClinicApp());
}

class SusmithaClinicApp extends StatelessWidget {
  const SusmithaClinicApp({super.key, this.service});

  final SupabaseClinicService? service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Susmitha's Homoeo Clinic",
      debugShowCheckedModeBanner: false,
      theme: ClinicTheme.buildTheme(),
      home: _ClinicRootHost(service: service),
    );
  }
}

class _ClinicRootHost extends StatefulWidget {
  const _ClinicRootHost({this.service});

  final SupabaseClinicService? service;

  @override
  State<_ClinicRootHost> createState() => _ClinicRootHostState();
}

class _ClinicRootHostState extends State<_ClinicRootHost> {
  late final SupabaseClinicService _service;
  late final bool _ownsService;
  late Future<ClinicDataBundle> _bundleFuture;

  ClinicRoute _activeRoute = ClinicRoute.home;
  String? _prefillProblem;

  @override
  void initState() {
    super.initState();
    _ownsService = widget.service == null;
    _service = widget.service ?? SupabaseClinicService();
    _bundleFuture = _service.fetchClinicBundle();
  }

  @override
  void dispose() {
    if (_ownsService) {
      _service.dispose();
    }
    super.dispose();
  }

  void _navigate(ClinicRoute route, {String? prefillProblem}) {
    setState(() {
      _activeRoute = route;
      if (prefillProblem != null) {
        _prefillProblem = prefillProblem;
      } else if (route != ClinicRoute.bookAppointment) {
        _prefillProblem = null;
      }
    });
  }

  void _retryLoad() {
    setState(() {
      _bundleFuture = _service.fetchClinicBundle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ClinicDataBundle>(
      future: _bundleFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingScreen();
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildSetupErrorScreen(snapshot.error);
        }

        final data = snapshot.data!;
        return ClinicPageShell(
          data: data,
          activeRoute: _activeRoute,
          onNavigate: _navigate,
          body: _buildPage(data),
        );
      },
    );
  }

  Widget _buildPage(ClinicDataBundle data) {
    switch (_activeRoute) {
      case ClinicRoute.home:
        return HomePage(data: data, onNavigate: _navigate);
      case ClinicRoute.aboutDoctor:
        return AboutDoctorPage(data: data, onNavigate: _navigate);
      case ClinicRoute.treatments:
        return TreatmentsPage(data: data, onNavigate: _navigate);
      case ClinicRoute.whyHomoeopathy:
        return WhyHomoeopathyPage(data: data, onNavigate: _navigate);
      case ClinicRoute.timings:
        return TimingsPage(data: data, onNavigate: _navigate);
      case ClinicRoute.contact:
        return ContactPage(
          data: data,
          service: _service,
          onNavigate: _navigate,
        );
      case ClinicRoute.bookAppointment:
        return BookAppointmentPage(
          data: data,
          service: _service,
          onNavigate: _navigate,
          initialProblem: _prefillProblem,
        );
    }
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: ClinicColors.heroMintTop,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LotusCaduceusMark(size: 76),
            const SizedBox(height: 16),
            Text(
              "Susmitha's",
              style: ClinicTheme.serifDisplay(
                size: 30,
                color: ClinicColors.deepTealHeading,
                height: 1.05,
              ),
            ),
            Text(
              'Homoeo Clinic',
              style: ClinicTheme.serifDisplay(
                size: 24,
                weight: FontWeight.w600,
                fontStyle: FontStyle.italic,
                color: ClinicColors.primaryTeal,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Natural Healing • Lasting Relief',
              style: ClinicTheme.body(
                size: 12.5,
                weight: FontWeight.w500,
                color: ClinicColors.textMuted,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupErrorScreen(Object? error) {
    return Scaffold(
      backgroundColor: ClinicColors.heroMintTop,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: ClinicColors.pureWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ClinicColors.borderLight),
                boxShadow: ClinicTheme.cardShadow,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LotusCaduceusMark(size: 54),
                  const SizedBox(height: 12),
                  Text(
                    'Connect Supabase Tables',
                    style: ClinicTheme.serifDisplay(
                      size: 24,
                      color: ClinicColors.deepTealHeading,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'This app loads all clinic content dynamically from your Supabase database (zero hardcoded data). '
                    'Please run supabase/schema.sql in your Supabase SQL Editor, then click Retry.',
                    textAlign: TextAlign.center,
                    style: ClinicTheme.body(
                        size: 13.5, color: ClinicColors.textBody),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: ClinicColors.closedRedBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${error ?? "Unable to fetch clinic data"}',
                      style: ClinicTheme.body(
                        size: 12,
                        color: ClinicColors.closedRedText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ClinicColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: _retryLoad,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retry Connection'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
