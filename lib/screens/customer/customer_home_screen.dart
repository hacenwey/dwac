import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../l10n/app_localizations.dart';
import '../../models/medicine_request.dart';
import '../../services/firebase_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';

/// Anonymous customer landing: lists every request linked to the phone
/// number saved on this device, and exposes the "new request" button.
///
/// The screen has two visible states:
///   * **No guest profile yet** → big call-to-action card prompting the
///     visitor to file their first request.
///   * **Has guest profile** → list of their requests + FAB for a new one.
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final store = FirebaseService.instance;
    final phone = store.guestPhone;

    return Scaffold(
      appBar: AppBar(
        title: Text(phone == null ? t.roleCustomer : t.myRequests),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: _HeroCard(
                onTap: () => context.push('/customer/new'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(
                    t.myRequests,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (phone != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '· $phone',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: phone == null
                  ? EmptyState(
                      icon: Icons.add_circle_outline,
                      message: t.noRequests,
                    )
                  : StreamBuilder<List<MedicineRequest>>(
                      stream: store.requestsStream,
                      initialData: store.getRequests(),
                      builder: (context, snap) {
                        final all = snap.data ?? [];
                        final mine = all
                            .where((r) => r.customerId == phone)
                            .toList()
                          ..sort(
                              (a, b) => b.createdAt.compareTo(a.createdAt));
                        if (mine.isEmpty) {
                          return EmptyState(
                            icon: Icons.inbox_outlined,
                            message: t.noRequests,
                          );
                        }
                        return ListView.builder(
                          padding:
                              const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          itemCount: mine.length,
                          itemBuilder: (_, i) => _RequestTile(req: mine[i]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/customer/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(t.newRequest),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onTap;
  const _HeroCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = AppLocalizations.of(context)!;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                scheme.primary,
                scheme.secondary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.25),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.onPrimary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(Icons.medical_services_outlined,
                      color: scheme.onPrimary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.newRequest,
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t.tagline,
                        style: TextStyle(
                          color: scheme.onPrimary.withValues(alpha: 0.92),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isRtl
                      ? Icons.arrow_back_rounded
                      : Icons.arrow_forward_rounded,
                  color: scheme.onPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  final MedicineRequest req;
  const _RequestTile({required this.req});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final names = req.medicines.map((m) => m.name).join(', ');
    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            req.prescriptionImagePath != null
                ? Icons.image_outlined
                : Icons.medication_outlined,
            color: scheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          names.isEmpty ? t.uploadPrescription : names,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            DateFormat.yMd(Localizations.localeOf(context).languageCode)
                .add_Hm()
                .format(req.createdAt),
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
          ),
        ),
        trailing: StatusChip(status: req.status),
        onTap: () => context.push('/customer/request/${req.id}'),
      ),
    );
  }
}
