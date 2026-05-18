import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine_request.dart';

class StatusChip extends StatelessWidget {
  final RequestStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = AppLocalizations.of(context)!;
    late final String label;
    late final Color bg;
    late final Color fg;
    switch (status) {
      case RequestStatus.pending:
        label = t.statusPending;
        bg = scheme.surfaceContainerHighest;
        fg = scheme.onSurfaceVariant;
        break;
      case RequestStatus.underReview:
        label = t.statusUnderReview;
        bg = scheme.tertiaryContainer;
        fg = scheme.onTertiaryContainer;
        break;
      case RequestStatus.responded:
        label = t.statusResponded;
        bg = scheme.secondaryContainer;
        fg = scheme.onSecondaryContainer;
        break;
      case RequestStatus.validated:
        label = t.statusValidated;
        bg = scheme.primaryContainer;
        fg = scheme.onPrimaryContainer;
        break;
      case RequestStatus.rejected:
        label = t.statusRejected;
        bg = scheme.errorContainer;
        fg = scheme.onErrorContainer;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
