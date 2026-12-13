import 'package:material_ui/material_ui.dart';

/// Displays a show's network image with a loading spinner and a fallback placeholder.
class ShowImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double placeholderIconSize;

  const ShowImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.placeholderIconSize = 48,
  });

  bool get _hasValidNetworkUrl {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _buildPlaceholder(BuildContext context, {bool isError = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: width,
      color: colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        isError ? Icons.broken_image_outlined : Icons.stadium_outlined,
        size: placeholderIconSize,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasValidNetworkUrl) {
      return _buildPlaceholder(context);
    }

    return Image.network(
      imageUrl.trim(),
      height: height,
      width: width,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        final expectedBytes = loadingProgress.expectedTotalBytes;
        final progress = expectedBytes != null && expectedBytes > 0
            ? loadingProgress.cumulativeBytesLoaded / expectedBytes
            : null;
        return Container(
          height: height,
          width: width,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: CircularProgressIndicator(value: progress),
        );
      },
      errorBuilder: (context, _, _) =>
          _buildPlaceholder(context, isError: true),
    );
  }
}
