import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../models/medicine_request.dart';
import '../../models/pharmacy_response.dart';
import '../../services/firebase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_chip.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.adminPanel),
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
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: t.pendingValidation),
              Tab(text: t.statusUnderReview),
              Tab(text: t.history),
            ],
          ),
        ),
        body: Column(
          children: [
            const _StatsStrip(),
            Expanded(
              child: TabBarView(
                children: [
                  _RequestsList(
                    filter: (r) => r.status == RequestStatus.responded,
                    emptyMsg: t.noPendingResponses,
                  ),
                  _RequestsList(
                    filter: (r) =>
                        r.status == RequestStatus.underReview ||
                        r.status == RequestStatus.pending,
                    emptyMsg: t.noRequests,
                  ),
                  _RequestsList(
                    filter: (r) =>
                        r.status == RequestStatus.validated ||
                        r.status == RequestStatus.rejected,
                    emptyMsg: t.noRequests,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return StreamBuilder<List<MedicineRequest>>(
      stream: FirebaseService.instance.requestsStream,
      initialData: FirebaseService.instance.getRequests(),
      builder: (context, snap) {
        final all = snap.data ?? const <MedicineRequest>[];
        final total = all.length;
        final toValidate =
            all.where((r) => r.status == RequestStatus.responded).length;
        final inProgress = all
            .where((r) =>
                r.status == RequestStatus.underReview ||
                r.status == RequestStatus.pending)
            .length;
        final validated =
            all.where((r) => r.status == RequestStatus.validated).length;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatCard(
                icon: Icons.inventory_2_outlined,
                value: '$total',
                label: t.statTotal,
                accent: AppTheme.brandBlueDark,
              ),
              StatCard(
                icon: Icons.pending_actions_outlined,
                value: '$toValidate',
                label: t.statToValidate,
                accent: AppTheme.brandGreen,
              ),
              StatCard(
                icon: Icons.hourglass_top_rounded,
                value: '$inProgress',
                label: t.statInProgress,
                accent: AppTheme.brandGreenLight,
              ),
              StatCard(
                icon: Icons.verified_outlined,
                value: '$validated',
                label: t.statValidated,
                accent: AppTheme.brandBlue,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RequestsList extends StatelessWidget {
  final bool Function(MedicineRequest) filter;
  final String emptyMsg;
  const _RequestsList({required this.filter, required this.emptyMsg});

  @override
  Widget build(BuildContext context) {
    final store = FirebaseService.instance;
    return StreamBuilder<List<MedicineRequest>>(
      stream: store.requestsStream,
      initialData: store.getRequests(),
      builder: (context, snap) {
        final reqs = (snap.data ?? []).where(filter).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (reqs.isEmpty) {
          return EmptyState(icon: Icons.inbox_outlined, message: emptyMsg);
        }
        return StreamBuilder<List<PharmacyResponse>>(
          stream: store.responsesStream,
          initialData: store.getResponses(),
          builder: (context, rsnap) {
            final responses = rsnap.data ?? [];
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: reqs.length,
              itemBuilder: (_, i) {
                final r = reqs[i];
                final count =
                    responses.where((rr) => rr.requestId == r.id).length;
                return _AdminTile(req: r, responseCount: count);
              },
            );
          },
        );
      },
    );
  }
}

class _AdminTile extends StatelessWidget {
  final MedicineRequest req;
  final int responseCount;
  const _AdminTile({required this.req, required this.responseCount});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = AppLocalizations.of(context)!;
    final df = DateFormat.yMd(Localizations.localeOf(context).languageCode)
        .add_Hm();
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/admin/request/${req.id}'),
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
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.assignment_outlined,
                        color: scheme.onSecondaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(req.customerName,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700)),
                        Text(df.format(req.createdAt),
                            style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                  StatusChip(status: req.status),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.medication_outlined,
                      size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(t.medicineCount(req.medicines.length),
                      style: TextStyle(
                          color: scheme.onSurfaceVariant, fontSize: 12)),
                  const SizedBox(width: 14),
                  Icon(Icons.local_pharmacy_outlined,
                      size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text('$responseCount ${t.response.toLowerCase()}(s)',
                      style: TextStyle(
                          color: scheme.onSurfaceVariant, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
