import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine_request.dart';
import '../theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  final RequestStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    late final String label;
    late final Color color; // accent (used for dot + text)
    switch (status) {
      case RequestStatus.pending:
        label = t.statusPending;
        color = Colors.grey.shade600;
        break;
      case RequestStatus.underReview:
        label = t.statusUnderReview;
        color = AppTheme.brandGreenLight;
        break;
      case RequestStatus.responded:
        label = t.statusResponded;
        color = AppTheme.brandGreen;
        break;
      case RequestStatus.validated:
        label = t.statusValidated;
        color = AppTheme.brandBlue;
        break;
      case RequestStatus.rejected:
        label = t.statusRejected;
        color = Theme.of(context).colorScheme.error;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
