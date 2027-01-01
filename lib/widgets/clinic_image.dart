import 'package:material_ui/material_ui.dart';
import '../theme/clinic_theme.dart';

/// Renders either a remote URL (`http://` / `https://` e.g. Supabase Storage)
/// or a bundled local asset (`assets/images/...`) stored in Supabase tables.
class ClinicImage extends StatelessWidget {
  const ClinicImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
  });

  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final trimmed = source.trim();
    Widget image;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      image = Image.network(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    } else if (trimmed.isNotEmpty) {
      image = Image.asset(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    } else {
      image = _placeholder();
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: ClinicColors.softMintBg,
      alignment: Alignment.center,
      child: const Icon(
        Icons.local_hospital_outlined,
        color: ClinicColors.primaryTeal,
        size: 32,
      ),
    );
  }
}
