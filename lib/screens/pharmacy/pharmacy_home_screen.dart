import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/medicine_request.dart';
import '../../models/pharmacy_response.dart';
import '../../providers/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_chip.dart';

class PharmacyHomeScreen extends StatelessWidget {
  const PharmacyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final store = FirebaseService.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.pharmacyInbox),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_pharmacy_outlined,
                      color: Theme.of(context).colorScheme.onPrimaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (user.address != null)
                          Text(
                            user.address!,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer
                                  .withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<MedicineRequest>>(
                stream: store.requestsStream,
                initialData: store.getRequests(),
                builder: (context, snap) {
                  final reqs = (snap.data ?? [])
                      .where((r) =>
                          r.status == RequestStatus.underReview ||
                          r.status == RequestStatus.pending)
                      .toList()
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                  if (reqs.isEmpty) {
                    return EmptyState(
                      icon: Icons.inbox_outlined,
                      message: t.noRequests,
                    );
                  }
                  return StreamBuilder<List<PharmacyResponse>>(
                    stream: store.responsesStream,
                    initialData: store.getResponses(),
                    builder: (context, rsnap) {
                      final mine = (rsnap.data ?? [])
                          .where((r) => r.pharmacyId == user.id)
                          .map((r) => r.requestId)
                          .toSet();
                      final pending =
                          reqs.where((r) => !mine.contains(r.id)).toList();
                      if (pending.isEmpty) {
                        return EmptyState(
                          icon: Icons.check_circle_outline,
                          message: t.noRequests,
                        );
                      }
                      return ListView.builder(
                        padding:
                            const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: pending.length,
                        itemBuilder: (_, i) => _InboxTile(req: pending[i]),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  final MedicineRequest req;
  const _InboxTile({required this.req});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final names = req.medicines.map((m) => m.name).join(', ');
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/pharmacy/respond/${req.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      req.prescriptionImagePath != null
                          ? Icons.image_outlined
                          : Icons.medication_outlined,
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req.customerName,
                          style:
                              const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          DateFormat.yMd(Localizations.localeOf(context)
                                  .languageCode)
                              .add_Hm()
                              .format(req.createdAt),
                          style: TextStyle(
                              color: scheme.onSurfaceVariant, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(status: req.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                names.isEmpty ? t.uploadPrescription : names,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: scheme.onSurface),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonalIcon(
                  onPressed: () =>
                      context.push('/pharmacy/respond/${req.id}'),
                  icon: const Icon(Icons.reply_rounded, size: 18),
                  label: Text(t.respondToRequest),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
