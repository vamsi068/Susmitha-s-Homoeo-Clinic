import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Live interactive Google Maps embed for Flutter Web using the exact
/// coordinates & clinic name stored in Supabase `clinic_settings`.
class ClinicInteractiveMap extends StatefulWidget {
  const ClinicInteractiveMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.zoom,
    required this.clinicName,
    required this.fallbackImageUrl,
  });

  final double latitude;
  final double longitude;
  final int zoom;
  final String clinicName;
  final String fallbackImageUrl;

  @override
  State<ClinicInteractiveMap> createState() => _ClinicInteractiveMapState();
}

class _ClinicInteractiveMapState extends State<ClinicInteractiveMap> {
  static int _viewCounter = 0;
  late final String _viewType;
  late web.HTMLIFrameElement _iframe;

  String _buildEmbedUrl() {
    final encodedLabel = Uri.encodeComponent(widget.clinicName);
    return 'https://maps.google.com/maps'
        '?q=${widget.latitude},${widget.longitude}+($encodedLabel)'
        '&hl=en&t=m&z=${widget.zoom}&ie=UTF8&iwloc=B&output=embed';
  }

  @override
  void initState() {
    super.initState();
    _viewCounter++;
    _viewType = 'susmitha-google-map-$_viewCounter';

    _iframe = web.HTMLIFrameElement()
      ..src = _buildEmbedUrl()
      ..style.border = '0'
      ..style.width = '100%'
      ..style.height = '100%'
      ..allowFullscreen = true
      ..loading = 'lazy'
      ..referrerPolicy = 'no-referrer-when-downgrade';

    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _iframe,
    );
  }

  @override
  void didUpdateWidget(covariant ClinicInteractiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude ||
        oldWidget.zoom != widget.zoom ||
        oldWidget.clinicName != widget.clinicName) {
      _iframe.src = _buildEmbedUrl();
    }
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
