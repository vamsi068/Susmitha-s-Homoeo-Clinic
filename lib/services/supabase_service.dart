import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/clinic_models.dart';

class SupabaseApiException implements Exception {
  const SupabaseApiException(this.message, {this.statusCode, this.details});

  final String message;
  final int? statusCode;
  final String? details;

  @override
  String toString() =>
      statusCode != null ? 'SupabaseApiException($statusCode): $message' : message;
}

/// Live Supabase Data API client (PostgREST) — no hardcoded clinic data,
/// no login required for visitors.
class SupabaseClinicService {
  SupabaseClinicService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  Uri _endpoint(String table, [Map<String, String>? query]) {
    final base = Uri.parse('${SupabaseConfig.restBaseUrl}/$table');
    if (query == null || query.isEmpty) return base;
    return base.replace(queryParameters: query);
  }

  Future<List<Map<String, dynamic>>> _getRows(
    String table, {
    Map<String, String>? query,
  }) async {
    final response = await _client.get(
      _endpoint(table, query),
      headers: SupabaseConfig.readHeaders,
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(
        'Failed to load "$table" from Supabase (HTTP ${response.statusCode}). '
        'Make sure you ran supabase/schema.sql in your Supabase SQL Editor.',
        statusCode: response.statusCode,
        details: response.body,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw SupabaseApiException(
        'Unexpected response format from "$table".',
        statusCode: response.statusCode,
      );
    }
    return decoded.whereType<Map<String, dynamic>>().toList();
  }

  /// Fetches all dynamic clinic data in parallel from Supabase tables.
  Future<ClinicDataBundle> fetchClinicBundle() async {
    final results = await Future.wait([
      _getRows('clinic_settings', query: {'slug': 'eq.default', 'limit': '1'}),
      _getRows('doctor_profile', query: {'slug': 'eq.primary', 'limit': '1'}),
      _getRows(
        'treatments',
        query: {'is_active': 'eq.true', 'order': 'display_order.asc'},
      ),
      _getRows(
        'site_highlights',
        query: {'is_active': 'eq.true', 'order': 'display_order.asc'},
      ),
      _getRows('clinic_timings', query: {'order': 'display_order.asc'}),
      _getRows('page_contents'),
    ]);

    final settingsRows = results[0];
    final doctorRows = results[1];
    final treatmentRows = results[2];
    final highlightRows = results[3];
    final timingRows = results[4];
    final pageRows = results[5];

    if (settingsRows.isEmpty || doctorRows.isEmpty) {
      throw const SupabaseApiException(
        'Supabase tables exist but contain no clinic seed data yet. '
        'Please run the complete supabase/schema.sql script in your Supabase SQL Editor.',
      );
    }

    final pagesMap = <String, PageContent>{};
    for (final row in pageRows) {
      final content = PageContent.fromJson(row);
      pagesMap[content.pageKey] = content;
    }

    return ClinicDataBundle(
      settings: ClinicSettings.fromJson(settingsRows.first),
      doctor: DoctorProfile.fromJson(doctorRows.first),
      treatments: treatmentRows.map(TreatmentItem.fromJson).toList(),
      highlights: highlightRows.map(SiteHighlight.fromJson).toList(),
      timings: timingRows.map(ClinicTiming.fromJson).toList(),
      pages: pagesMap,
    );
  }

  /// Saves a patient appointment into `public.appointments` via Supabase REST API.
  Future<void> submitAppointment(AppointmentRequest request) async {
    final response = await _client.post(
      _endpoint('appointments'),
      headers: SupabaseConfig.writeHeaders,
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(
        'Could not save appointment (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
        details: response.body,
      );
    }
  }

  /// Saves a contact form message into `public.contact_messages` via Supabase REST API.
  Future<void> submitContactMessage(ContactMessageRequest request) async {
    final response = await _client.post(
      _endpoint('contact_messages'),
      headers: SupabaseConfig.writeHeaders,
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SupabaseApiException(
        'Could not send message (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
        details: response.body,
      );
    }
  }

  void dispose() {
    _client.close();
  }
}
