import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_fonts/google_fonts.dart';

/// Cached check so the fallback decision only runs once.
Future<bool>? _hasLogoAsset;

Future<bool> _resolveLogoAsset() {
  return _hasLogoAsset ??= () async {
    try {
      await rootBundle.load('assets/images/logo.png');
      return true;
    } catch (_) {
      return false;
    }
  }();
}

class AppLogo extends StatelessWidget {
  final double size;
  final bool showName;
  // The brand image already contains the "Dwac" + "دوائك" wordmark, so the
  // text under the logo is off by default to avoid duplication.
  const AppLogo({super.key, this.size = 72, this.showName = false});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FutureBuilder<bool>(
          future: _resolveLogoAsset(),
          builder: (context, snap) {
            final hasAsset = snap.data ?? false;
            return SizedBox(
              width: size,
              height: size,
              child: hasAsset ? _LogoImage(size: size) : _LogoFallback(size: size),
            );
          },
        ),
        if (showName) ...[
          const SizedBox(height: 12),
          Text(
            'Dwac',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w800,
              fontSize: size * 0.36,
              letterSpacing: 1,
              color: scheme.primary,
            ),
          ),
        ],
      ],
    );
  }
}

class _LogoImage extends StatelessWidget {
  final double size;
  const _LogoImage({required this.size});

  @override
  Widget build(BuildContext context) {
    // The brand logo is already circular and has a white interior — we render
    // it inside a thin tinted frame so it sits well on both dark + light
    // surfaces.
    return ClipOval(
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.all(size * 0.04),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _LogoFallback extends StatelessWidget {
  final double size;
  const _LogoFallback({required this.size});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Center(
        child: Icon(
          Icons.medication_liquid_rounded,
          color: scheme.onPrimary,
          size: size * 0.55,
        ),
      ),
    );
  }
}
