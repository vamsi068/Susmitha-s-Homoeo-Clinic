import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:susmitha_homoeo_clinic/config/supabase_config.dart';
import 'package:susmitha_homoeo_clinic/main.dart';
import 'package:susmitha_homoeo_clinic/models/clinic_models.dart';
import 'package:susmitha_homoeo_clinic/services/supabase_service.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

http.Response _okJson(Object data) => http.Response(
      jsonEncode(data),
      200,
      headers: _jsonHeaders,
    );

MockClient _buildMockSupabaseClient({
  void Function(http.Request)? onPost,
}) {
  return MockClient((request) async {
    // Verify publishable key header is present and NOT sent as Bearer JWT
    expect(request.headers['apikey'], SupabaseConfig.publishableKey);
    expect(request.headers.containsKey('Authorization'), isFalse);

    if (request.method == 'POST') {
      onPost?.call(request);
      return http.Response('', 201, headers: _jsonHeaders);
    }

    final path = request.url.path;
    if (path.endsWith('/clinic_settings')) {
      return _okJson([
        {
          'slug': 'default',
          'clinic_name': "Susmitha's Homoeo Clinic",
          'clinic_name_line1': "Susmitha's",
          'clinic_name_line2': 'Homoeo Clinic',
          'logo_tagline': 'Natural Healing • Lasting Relief',
          'top_bar_tagline': 'Homoeopathic Care for Acute & Chronic Complaints',
          'email': 'susmithahomoeopathy@gmail.com',
          'phone': '9493660325',
          'whatsapp_number': '919493660325',
          'timings_short': 'Mon - Sat : 11:00 AM - 1:30 PM & 4:30 PM - 7:30 PM',
          'days_open': 'Monday - Saturday',
          'days_short': 'Mon - Sat',
          'morning_hours': '11:00 AM - 1:30 PM',
          'evening_hours': '4:30 PM - 7:30 PM',
          'closed_day': 'Sunday Closed',
          'address': "Susmitha's Homoeo Clinic",
          'map_directions_url':
              'https://www.google.com/maps/place/Susmitha+homoeo+clinic/@16.5016062,80.6709358,21z/data=!4m6!3m5!1s0x3a35fb003ec49d73:0xf2d46f65cf5b1b12!8m2!3d16.501565!4d80.6710282!16s%2Fg%2F11wb7nx2v6?entry=ttu',
          'map_latitude': 16.501565,
          'map_longitude': 80.6710282,
          'map_zoom': 18,
          'map_image_url': 'assets/images/clinic_map.jpg',
          'globules_image_url': 'assets/images/homoeo_globules.jpg',
          'bottles_trio_image_url': 'assets/images/homoeo_bottles_trio.jpg',
          'online_consult_image_url':
              'assets/images/online_consultation_video.jpg',
          'copyright_text':
              "© 2025 Susmitha's Homoeo Clinic. All Rights Reserved.",
          'developer_credit': 'Developed by Thirumani IT Solutions',
          'footer_tagline': 'We treat all acute & chronic complaints',
        }
      ]);
    }
    if (path.endsWith('/doctor_profile')) {
      return _okJson([
        {
          'slug': 'primary',
          'full_name': 'Dr.Ch.L.S. Susmitha',
          'display_heading_prefix': 'Meet Dr. Ch.L.S.',
          'display_heading_highlight': 'Susmitha',
          'qualifications': 'B.H.M.S. (PG-FHPC)',
          'registration_no': '1600/H/2023',
          'role_title': 'Homoeopathic Consultant',
          'hero_subtitle': 'Homoeopathic Consultant dedicated to healing.',
          'short_bio': 'Qualified Homoeopathic Consultant.',
          'quote': 'Lasting healing for every patient.',
          'badge_text': 'We treat all acute & chronic complaints',
          'portrait_url': 'assets/images/doctor_portrait.jpg',
          'desk_photo_url': 'assets/images/doctor_desk.jpg',
          'approach_highlights': [
            {
              'icon': 'graduation',
              'title': 'Qualified & Registered',
              'subtitle': 'B.H.M.S. (PG-FHPC)',
            }
          ],
        }
      ]);
    }
    if (path.endsWith('/treatments')) {
      return _okJson([
        {
          'id': 1,
          'slug': 'respiratory-problems',
          'title': 'Respiratory Problems',
          'short_title': 'Respiratory Problems',
          'icon_key': 'lungs',
          'icon_bg_hex': '#E3F5F2',
          'icon_color_hex': '#1E8C80',
          'home_conditions': ['Cough', 'Asthma'],
          'detailed_conditions': ['Cough', 'Asthma', 'Allergic Rhinitis'],
          'description': 'Gentle respiratory care.',
          'image_url': 'assets/images/treat_respiratory.jpg',
          'show_in_footer': true,
          'display_order': 1,
        }
      ]);
    }
    if (path.endsWith('/site_highlights')) {
      return _okJson([
        {
          'section_key': 'trust_strip',
          'slug': 'strip-safe',
          'title': 'Safe & Natural',
          'subtitle': 'Gentle Healing',
          'icon_key': 'lotus',
          'display_order': 1,
        },
        {
          'section_key': 'hero_badges',
          'slug': 'hero-natural',
          'title': 'Natural & Safe',
          'subtitle': 'No Side Effects',
          'icon_key': 'shield_leaf',
          'display_order': 1,
        },
      ]);
    }
    if (path.endsWith('/clinic_timings')) {
      return _okJson([
        {
          'day_name': 'Monday',
          'morning_slot': '11:00 AM - 1:30 PM',
          'evening_slot': '4:30 PM - 7:30 PM',
          'is_open': true,
          'notes': 'Open',
          'display_order': 1,
        }
      ]);
    }
    if (path.endsWith('/page_contents')) {
      return _okJson([
        {
          'page_key': 'home',
          'badge_text': 'TRUSTED HOMOEOPATHIC CARE',
          'title_line1': 'Gentle Healing,',
          'title_line2': 'Root-Cause Relief',
          'subtitle': 'for Acute & Chronic Complaints',
          'description': 'Personalised homoeopathic treatment.',
          'extra': {
            'treatments_eyebrow': 'OUR TREATMENTS',
            'treatments_heading': 'Conditions We Treat',
          },
        },
        {
          'page_key': 'about',
          'badge_text': 'ABOUT DOCTOR',
          'title_line1': 'Meet Dr. Ch.L.S.',
          'title_line2': 'Susmitha',
          'subtitle': 'Homoeopathic Consultant',
          'description': 'Dedicated to root-cause healing.',
          'extra': {},
        },
        {
          'page_key': 'treatments',
          'badge_text': 'OUR TREATMENTS',
          'title_line1': 'Treatments',
          'title_line2': 'Acute & Chronic',
          'subtitle': 'Complaints',
          'description': 'Comprehensive homoeopathic care.',
          'extra': {},
        },
        {
          'page_key': 'why_homoeopathy',
          'badge_text': 'WHY HOMOEOPATHY',
          'title_line1': 'Healing That',
          'title_line2': 'Goes Deeper',
          'subtitle': 'Safe Medicine',
          'description': 'Holistic homoeopathy.',
          'extra': {},
        },
        {
          'page_key': 'timings',
          'badge_text': 'CLINIC SCHEDULE',
          'title_line1': 'Clinic Timings &',
          'title_line2': 'Consultation Hours',
          'subtitle': 'In-Clinic & Online',
          'description': 'Mon - Sat consultation hours.',
          'extra': {},
        },
        {
          'page_key': 'contact',
          'badge_text': 'GET IN TOUCH',
          'title_line1': "We're Here to",
          'title_line2': 'Help You Heal',
          'subtitle': 'Reach out',
          'description': 'Contact us anytime.',
          'extra': {},
        },
        {
          'page_key': 'book_appointment',
          'badge_text': 'BOOK APPOINTMENT',
          'title_line1': 'Book Your',
          'title_line2': 'Appointment',
          'subtitle': 'Visit us in clinic or consult online.',
          'description': 'Fill the form and confirm on WhatsApp.',
          'extra': {},
        },
      ]);
    }
    return _okJson([]);
  });
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Loads Supabase clinic data and shares header/footer across pages',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final service = SupabaseClinicService(client: _buildMockSupabaseClient());
    await tester.pumpWidget(SusmithaClinicApp(service: service));
    await tester.pumpAndSettle();

    // Home page content loaded from Supabase
    expect(find.text('Gentle Healing,'), findsOneWidget);
    expect(find.text('Root-Cause Relief'), findsOneWidget);
    expect(find.text('Conditions We Treat'), findsOneWidget);

    // Shared header & footer visible
    expect(find.text('About Doctor'), findsWidgets);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // Navigate to About Doctor
    await tester.tap(find.text('About Doctor').first);
    await tester.pumpAndSettle();
    expect(find.text('About Dr. Susmitha'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // Navigate to Treatments
    await tester.tap(find.text('Treatments').first);
    await tester.pumpAndSettle();
    expect(find.text('Conditions We Treat'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // Navigate to Why Homoeopathy
    await tester.tap(find.text('Why Homoeopathy').first);
    await tester.pumpAndSettle();
    expect(find.text('More Than Symptom Relief'), findsOneWidget);
    expect(find.text('The Homoeopathy Way'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // Navigate to Timings
    await tester.tap(find.text('Timings').first);
    await tester.pumpAndSettle();
    expect(find.text('Our Clinic Timings'), findsOneWidget);
    expect(find.text('Weekly Schedule at a Glance'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // Navigate to Contact
    await tester.tap(find.text('Contact').first);
    await tester.pumpAndSettle();
    expect(find.text('Send Us a Message'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsOneWidget);

    // Navigate to Book Appointment
    await tester.tap(find.text('Book Appointment').first);
    await tester.pumpAndSettle();
    expect(find.text('Submit on WhatsApp'), findsOneWidget);
    expect(find.text('Developed by Thirumani IT Solutions'), findsWidgets);
  });

  test('Submits appointment and contact message to Supabase REST endpoints',
      () async {
    final postedEndpoints = <String>[];
    final postedPayloads = <Map<String, dynamic>>[];

    final service = SupabaseClinicService(
      client: _buildMockSupabaseClient(
        onPost: (req) {
          postedEndpoints.add(req.url.path);
          expect(req.headers['Prefer'], 'return=minimal');
          postedPayloads.add(jsonDecode(req.body) as Map<String, dynamic>);
        },
      ),
    );

    await service.submitAppointment(
      AppointmentRequest(
        fullName: 'Aarav Rao',
        phoneNumber: '9876543210',
        age: 32,
        healthProblem: 'Sinusitis',
        problemDescription: 'Recurring sinus headache',
        preferredDate: DateTime(2027, 1, 15),
        preferredTime: 'Morning',
        visitType: 'Online Consultation',
      ),
    );

    await service.submitContactMessage(
      const ContactMessageRequest(
        fullName: 'Meera Nair',
        phoneNumber: '9123456789',
        email: 'meera@example.com',
        treatmentCategory: 'Skin Problems',
        message: 'Need consultation for skin allergy',
        agreedToContact: true,
      ),
    );

    expect(postedEndpoints, ['/rest/v1/appointments', '/rest/v1/contact_messages']);
    expect(postedPayloads[0]['preferred_date'], '2027-01-15');
    expect(postedPayloads[0]['visit_type'], 'Online Consultation');
    expect(postedPayloads[1]['treatment_category'], 'Skin Problems');
    expect(postedPayloads[1]['agreed_to_contact'], isTrue);
  });
}
