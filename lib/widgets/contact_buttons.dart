import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

/// Two buttons that let the operator (admin or pharmacy) reach the customer
/// directly:
///   - **Call** uses the native `tel:` scheme so the phone dialer opens
///     pre-filled with the number.
///   - **WhatsApp** opens `https://wa.me/<intl>` which the device routes to
///     the installed WhatsApp app, falling back to web if missing.
class ContactButtons extends StatelessWidget {
  final String phone;
  // Default Mauritanian country code so 8-digit local numbers get a working
  // wa.me link. tel: keeps whatever the user has, since the dialer is
  // tolerant.
  final String defaultCountryCode;

  const ContactButtons({
    super.key,
    required this.phone,
    this.defaultCountryCode = '222',
  });

  /// Returns `<countrycode><number>` with no `+`, no spaces — wa.me wants
  /// digits only.
  String _waNumber() {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 10) return digits; // already includes country code
    return '$defaultCountryCode$digits';
  }

  Future<void> _call(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (!await launchUrl(uri)) {
      if (context.mounted) _toast(context, 'Impossible d\'ouvrir le téléphone');
    }
  }

  Future<void> _whatsapp(BuildContext context) async {
    final uri = Uri.parse('https://wa.me/${_waNumber()}');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) _toast(context, 'WhatsApp introuvable');
    }
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: () => _call(context),
            icon: const Icon(Icons.phone_rounded),
            label: Text(t.call),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _whatsapp(context),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.chat_rounded),
            label: Text(t.whatsapp),
          ),
        ),
      ],
    );
  }
}
