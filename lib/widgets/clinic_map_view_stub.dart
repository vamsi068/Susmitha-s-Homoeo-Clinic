import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/clinic_theme.dart';
import 'clinic_image.dart';
import 'clinic_logo.dart';

/// Live slippy-tile OpenStreetMap view for non-web platforms (Desktop & Mobile)
/// centered accurately on the clinic coordinates from Supabase, with working
/// zoom controls and offline/test asset fallback.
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
  late int _zoom;

  @override
  void initState() {
    super.initState();
    _zoom = widget.zoom.clamp(14, 19);
  }

  @override
  void didUpdateWidget(covariant ClinicInteractiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zoom != widget.zoom) {
      _zoom = widget.zoom.clamp(14, 19);
    }
  }

  (double, double) _latLngToTileXY(double lat, double lng, int zoom) {
    final n = math.pow(2.0, zoom).toDouble();
    final x = (lng + 180.0) / 360.0 * n;
    final latRad = lat * math.pi / 180.0;
    final y = (1.0 -
            math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
        2.0 *
        n;
    return (x, y);
  }

  @override
  Widget build(BuildContext context) {
    final (tileXFloat, tileYFloat) =
        _latLngToTileXY(widget.latitude, widget.longitude, _zoom);
    final centerTileX = tileXFloat.floor();
    final centerTileY = tileYFloat.floor();
    final fracX = tileXFloat - centerTileX;
    final fracY = tileYFloat - centerTileY;
    const tileSize = 256.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final originLeft = w / 2 - (1 + fracX) * tileSize;
        final originTop = h / 2 - (1 + fracY) * tileSize;

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Fallback base image while tiles load or if offline
              ClinicImage(source: widget.fallbackImageUrl, fit: BoxFit.cover),

              // Real 3x3 OpenStreetMap slippy tile grid centered on exact lat/lng
              for (var dy = -1; dy <= 1; dy++)
                for (var dx = -1; dx <= 1; dx++)
                  Positioned(
                    left: originLeft + (dx + 1) * tileSize,
                    top: originTop + (dy + 1) * tileSize,
                    width: tileSize,
                    height: tileSize,
                    child: Image.network(
                      'https://tile.openstreetmap.org/$_zoom/${centerTileX + dx}/${centerTileY + dy}.png',
                      fit: BoxFit.cover,
                      headers: const {
                        'User-Agent': 'SusmithaHomoeoClinicApp/1.0',
                      },
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),

              // Exact location marker at center
              const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 46,
                    color: ClinicColors.primaryTeal,
                  ),
                ),
              ),

              // Top-left Clinic Name Badge
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: ClinicTheme.subtleShadow,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SmallLotusIcon(
                        size: 15,
                        color: ClinicColors.primaryTeal,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.clinicName,
                        style: ClinicTheme.body(
                          size: 12,
                          weight: FontWeight.w700,
                          color: ClinicColors.deepTealHeading,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Top-right interactive zoom controls
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: ClinicTheme.subtleShadow,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () =>
                            setState(() => _zoom = (_zoom + 1).clamp(14, 19)),
                        child: const Padding(
                          padding: EdgeInsets.all(7),
                          child: Icon(
                            Icons.add,
                            size: 16,
                            color: ClinicColors.textDark,
                          ),
                        ),
                      ),
                      const Divider(height: 1, thickness: 1),
                      InkWell(
                        onTap: () =>
                            setState(() => _zoom = (_zoom - 1).clamp(14, 19)),
                        child: const Padding(
                          padding: EdgeInsets.all(7),
                          child: Icon(
                            Icons.remove,
                            size: 16,
                            color: ClinicColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
