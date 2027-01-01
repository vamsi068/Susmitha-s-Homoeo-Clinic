import 'package:material_ui/material_ui.dart';

class ClinicSettings {
  const ClinicSettings({
    required this.clinicName,
    required this.clinicNameLine1,
    required this.clinicNameLine2,
    required this.logoTagline,
    required this.topBarTagline,
    required this.email,
    required this.phone,
    required this.whatsappNumber,
    required this.timingsShort,
    required this.daysOpen,
    required this.daysShort,
    required this.morningHours,
    required this.eveningHours,
    required this.closedDay,
    required this.address,
    required this.mapDirectionsUrl,
    required this.mapLatitude,
    required this.mapLongitude,
    required this.mapZoom,
    required this.mapImageUrl,
    required this.globulesImageUrl,
    required this.bottlesTrioImageUrl,
    required this.onlineConsultImageUrl,
    required this.copyrightText,
    required this.developerCredit,
    required this.footerTagline,
  });

  final String clinicName;
  final String clinicNameLine1;
  final String clinicNameLine2;
  final String logoTagline;
  final String topBarTagline;
  final String email;
  final String phone;
  final String whatsappNumber;
  final String timingsShort;
  final String daysOpen;
  final String daysShort;
  final String morningHours;
  final String eveningHours;
  final String closedDay;
  final String address;
  final String mapDirectionsUrl;
  final double mapLatitude;
  final double mapLongitude;
  final int mapZoom;
  final String mapImageUrl;
  final String globulesImageUrl;
  final String bottlesTrioImageUrl;
  final String onlineConsultImageUrl;
  final String copyrightText;
  final String developerCredit;
  final String footerTagline;

  factory ClinicSettings.fromJson(Map<String, dynamic> json) {
    final directionsUrl = json['map_directions_url'] as String? ?? '';
    final parsedCoords = _extractLatLngFromUrl(directionsUrl);
    final lat = (json['map_latitude'] as num?)?.toDouble() ??
        parsedCoords?.$1 ??
        16.501565;
    final lng = (json['map_longitude'] as num?)?.toDouble() ??
        parsedCoords?.$2 ??
        80.6710282;
    final zoom = (json['map_zoom'] as num?)?.toInt() ?? 18;

    return ClinicSettings(
      clinicName: json['clinic_name'] as String? ?? '',
      clinicNameLine1: json['clinic_name_line1'] as String? ?? '',
      clinicNameLine2: json['clinic_name_line2'] as String? ?? '',
      logoTagline: json['logo_tagline'] as String? ?? '',
      topBarTagline: json['top_bar_tagline'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      whatsappNumber: json['whatsapp_number'] as String? ?? '',
      timingsShort: json['timings_short'] as String? ?? '',
      daysOpen: json['days_open'] as String? ?? '',
      daysShort: json['days_short'] as String? ?? '',
      morningHours: json['morning_hours'] as String? ?? '',
      eveningHours: json['evening_hours'] as String? ?? '',
      closedDay: json['closed_day'] as String? ?? '',
      address: json['address'] as String? ?? '',
      mapDirectionsUrl: directionsUrl,
      mapLatitude: lat,
      mapLongitude: lng,
      mapZoom: zoom,
      mapImageUrl: json['map_image_url'] as String? ?? '',
      globulesImageUrl: json['globules_image_url'] as String? ?? '',
      bottlesTrioImageUrl: json['bottles_trio_image_url'] as String? ?? '',
      onlineConsultImageUrl: json['online_consult_image_url'] as String? ?? '',
      copyrightText: json['copyright_text'] as String? ?? '',
      developerCredit: json['developer_credit'] as String? ?? '',
      footerTagline: json['footer_tagline'] as String? ?? '',
    );
  }

  /// Extracts (latitude, longitude) from Google Maps URLs containing
  /// `!3d<lat>!4d<lng>` (exact place pin) or `@<lat>,<lng>`.
  static (double, double)? _extractLatLngFromUrl(String url) {
    final pinMatch = RegExp(r'!3d(-?\d+\.\d+)!4d(-?\d+\.\d+)').firstMatch(url);
    if (pinMatch != null) {
      final lat = double.tryParse(pinMatch.group(1)!);
      final lng = double.tryParse(pinMatch.group(2)!);
      if (lat != null && lng != null) return (lat, lng);
    }
    final atMatch = RegExp(r'@(-?\d+\.\d+),(-?\d+\.\d+)').firstMatch(url);
    if (atMatch != null) {
      final lat = double.tryParse(atMatch.group(1)!);
      final lng = double.tryParse(atMatch.group(2)!);
      if (lat != null && lng != null) return (lat, lng);
    }
    return null;
  }
}

class ApproachHighlight {
  const ApproachHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String icon;
  final String title;
  final String subtitle;

  factory ApproachHighlight.fromJson(Map<String, dynamic> json) {
    return ApproachHighlight(
      icon: json['icon'] as String? ?? 'check_circle',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
    );
  }
}

class DoctorProfile {
  const DoctorProfile({
    required this.fullName,
    required this.displayHeadingPrefix,
    required this.displayHeadingHighlight,
    required this.qualifications,
    required this.registrationNo,
    required this.roleTitle,
    required this.heroSubtitle,
    required this.shortBio,
    required this.quote,
    required this.badgeText,
    required this.portraitUrl,
    required this.deskPhotoUrl,
    required this.approachHighlights,
  });

  final String fullName;
  final String displayHeadingPrefix;
  final String displayHeadingHighlight;
  final String qualifications;
  final String registrationNo;
  final String roleTitle;
  final String heroSubtitle;
  final String shortBio;
  final String quote;
  final String badgeText;
  final String portraitUrl;
  final String deskPhotoUrl;
  final List<ApproachHighlight> approachHighlights;

  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    final rawHighlights = json['approach_highlights'] as List<dynamic>? ?? [];
    return DoctorProfile(
      fullName: json['full_name'] as String? ?? '',
      displayHeadingPrefix: json['display_heading_prefix'] as String? ?? '',
      displayHeadingHighlight:
          json['display_heading_highlight'] as String? ?? '',
      qualifications: json['qualifications'] as String? ?? '',
      registrationNo: json['registration_no'] as String? ?? '',
      roleTitle: json['role_title'] as String? ?? '',
      heroSubtitle: json['hero_subtitle'] as String? ?? '',
      shortBio: json['short_bio'] as String? ?? '',
      quote: json['quote'] as String? ?? '',
      badgeText: json['badge_text'] as String? ?? '',
      portraitUrl: json['portrait_url'] as String? ?? '',
      deskPhotoUrl: json['desk_photo_url'] as String? ?? '',
      approachHighlights: rawHighlights
          .whereType<Map<String, dynamic>>()
          .map(ApproachHighlight.fromJson)
          .toList(),
    );
  }
}

class TreatmentItem {
  const TreatmentItem({
    required this.id,
    required this.slug,
    required this.title,
    required this.shortTitle,
    required this.iconKey,
    required this.iconBgColor,
    required this.iconColor,
    required this.homeConditions,
    required this.detailedConditions,
    required this.description,
    required this.imageUrl,
    required this.showInFooter,
    required this.displayOrder,
  });

  final int id;
  final String slug;
  final String title;
  final String shortTitle;
  final String iconKey;
  final Color iconBgColor;
  final Color iconColor;
  final List<String> homeConditions;
  final List<String> detailedConditions;
  final String description;
  final String imageUrl;
  final bool showInFooter;
  final int displayOrder;

  factory TreatmentItem.fromJson(Map<String, dynamic> json) {
    return TreatmentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      shortTitle: json['short_title'] as String? ?? '',
      iconKey: json['icon_key'] as String? ?? 'other',
      iconBgColor: _parseHexColor(json['icon_bg_hex'] as String?, 0xFFE3F5F2),
      iconColor: _parseHexColor(json['icon_color_hex'] as String?, 0xFF1E8C80),
      homeConditions: (json['home_conditions'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      detailedConditions: (json['detailed_conditions'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      showInFooter: json['show_in_footer'] as bool? ?? true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }

  static Color _parseHexColor(String? hex, int fallback) {
    if (hex == null || hex.isEmpty) return Color(fallback);
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      final value = int.tryParse('FF$cleaned', radix: 16);
      if (value != null) return Color(value);
    }
    return Color(fallback);
  }
}

class SiteHighlight {
  const SiteHighlight({
    required this.sectionKey,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    required this.displayOrder,
  });

  final String sectionKey;
  final String slug;
  final String title;
  final String subtitle;
  final String iconKey;
  final int displayOrder;

  factory SiteHighlight.fromJson(Map<String, dynamic> json) {
    return SiteHighlight(
      sectionKey: json['section_key'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      iconKey: json['icon_key'] as String? ?? 'check_circle',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class ClinicTiming {
  const ClinicTiming({
    required this.dayName,
    required this.morningSlot,
    required this.eveningSlot,
    required this.isOpen,
    required this.notes,
    required this.displayOrder,
  });

  final String dayName;
  final String morningSlot;
  final String eveningSlot;
  final bool isOpen;
  final String notes;
  final int displayOrder;

  factory ClinicTiming.fromJson(Map<String, dynamic> json) {
    return ClinicTiming(
      dayName: json['day_name'] as String? ?? '',
      morningSlot: json['morning_slot'] as String? ?? '',
      eveningSlot: json['evening_slot'] as String? ?? '',
      isOpen: json['is_open'] as bool? ?? true,
      notes: json['notes'] as String? ?? '',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class PageContent {
  const PageContent({
    required this.pageKey,
    required this.badgeText,
    required this.titleLine1,
    required this.titleLine2,
    required this.subtitle,
    required this.description,
    required this.extra,
  });

  final String pageKey;
  final String badgeText;
  final String titleLine1;
  final String titleLine2;
  final String subtitle;
  final String description;
  final Map<String, dynamic> extra;

  String extraText(String key, [String fallback = '']) {
    final val = extra[key];
    return val is String ? val : fallback;
  }

  factory PageContent.fromJson(Map<String, dynamic> json) {
    return PageContent(
      pageKey: json['page_key'] as String? ?? '',
      badgeText: json['badge_text'] as String? ?? '',
      titleLine1: json['title_line1'] as String? ?? '',
      titleLine2: json['title_line2'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      description: json['description'] as String? ?? '',
      extra: (json['extra'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

class AppointmentRequest {
  const AppointmentRequest({
    required this.fullName,
    required this.phoneNumber,
    required this.age,
    required this.healthProblem,
    required this.problemDescription,
    required this.preferredDate,
    required this.preferredTime,
    required this.visitType,
  });

  final String fullName;
  final String phoneNumber;
  final int age;
  final String healthProblem;
  final String problemDescription;
  final DateTime preferredDate;
  final String preferredTime;
  final String visitType;

  String get formattedDate {
    final y = preferredDate.year.toString().padLeft(4, '0');
    final m = preferredDate.month.toString().padLeft(2, '0');
    final d = preferredDate.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Map<String, dynamic> toJson() => {
        'full_name': fullName.trim(),
        'phone_number': phoneNumber.trim(),
        'age': age,
        'health_problem': healthProblem.trim(),
        'problem_description': problemDescription.trim(),
        'preferred_date': formattedDate,
        'preferred_time': preferredTime,
        'visit_type': visitType,
        'status': 'pending',
      };
}

class ContactMessageRequest {
  const ContactMessageRequest({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.treatmentCategory,
    required this.message,
    required this.agreedToContact,
  });

  final String fullName;
  final String phoneNumber;
  final String email;
  final String treatmentCategory;
  final String message;
  final bool agreedToContact;

  Map<String, dynamic> toJson() => {
        'full_name': fullName.trim(),
        'phone_number': phoneNumber.trim(),
        'email': email.trim().isEmpty ? null : email.trim(),
        'treatment_category':
            treatmentCategory.trim().isEmpty ? null : treatmentCategory.trim(),
        'message': message.trim(),
        'agreed_to_contact': agreedToContact,
        'status': 'new',
      };
}

class ClinicDataBundle {
  const ClinicDataBundle({
    required this.settings,
    required this.doctor,
    required this.treatments,
    required this.highlights,
    required this.timings,
    required this.pages,
  });

  final ClinicSettings settings;
  final DoctorProfile doctor;
  final List<TreatmentItem> treatments;
  final List<SiteHighlight> highlights;
  final List<ClinicTiming> timings;
  final Map<String, PageContent> pages;

  List<SiteHighlight> highlightsFor(String sectionKey) {
    return highlights.where((h) => h.sectionKey == sectionKey).toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }

  PageContent page(String key) {
    return pages[key] ??
        PageContent(
          pageKey: key,
          badgeText: '',
          titleLine1: '',
          titleLine2: '',
          subtitle: '',
          description: '',
          extra: const {},
        );
  }
}
