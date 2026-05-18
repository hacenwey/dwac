import 'dart:io';

import 'package:flutter/material.dart';

/// Renders a prescription image whether [pathOrUrl] is a local file path
/// (legacy / in-flight uploads) or a Firebase Storage download URL.
class PrescriptionImage extends StatelessWidget {
  final String pathOrUrl;
  final BoxFit fit;
  const PrescriptionImage({
    super.key,
    required this.pathOrUrl,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget fallback() => Container(
          color: scheme.surfaceContainerHighest,
          child: Icon(Icons.broken_image_outlined,
              size: 48, color: scheme.onSurfaceVariant),
        );
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return Image.network(
        pathOrUrl,
        fit: fit,
        loadingBuilder: (ctx, child, prog) {
          if (prog == null) return child;
          return Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: prog.expectedTotalBytes != null
                  ? prog.cumulativeBytesLoaded / prog.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (_, __, ___) => fallback(),
      );
    }
    final file = File(pathOrUrl);
    if (!file.existsSync()) return fallback();
    return Image.file(file, fit: fit, errorBuilder: (_, __, ___) => fallback());
  }
}
