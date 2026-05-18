import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../models/medicine_request.dart';
import '../../models/pharmacy_response.dart';
import '../../services/firebase_service.dart';
import '../../widgets/prescription_image.dart';
import '../../widgets/status_chip.dart';

class RequestDetailScreen extends StatelessWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final store = FirebaseService.instance;

    return Scaffold(
      appBar: AppBar(title: Text(t.details)),
      body: StreamBuilder<List<MedicineRequest>>(
        stream: store.requestsStream,
        initialData: store.getRequests(),
        builder: (context, snap) {
          final reqs = snap.data ?? [];
          final req = reqs.cast<MedicineRequest?>().firstWhere(
                (r) => r?.id == requestId,
                orElse: () => null,
              );
          if (req == null) {
            return Center(child: Text(t.noRequests));
          }
          return StreamBuilder<List<PharmacyResponse>>(
            stream: store.responsesStream,
            initialData: store.getResponses(),
            builder: (context, rsnap) {
              final all = rsnap.data ?? [];
              final validated = all
                  .where((r) =>
                      r.requestId == requestId &&
                      r.status == ResponseStatus.validated)
                  .toList();
              return _DetailBody(req: req, validated: validated);
            },
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final MedicineRequest req;
  final List<PharmacyResponse> validated;
  const _DetailBody({required this.req, required this.validated});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final df = DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
        .add_Hm();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${t.request} • ${df.format(req.createdAt)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            StatusChip(status: req.status),
          ],
        ),
        const SizedBox(height: 16),
        if (req.prescriptionImagePath != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: PrescriptionImage(pathOrUrl: req.prescriptionImagePath!),
            ),
          ),
        if (req.medicines.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            t.medicineCount(req.medicines.length),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          ...req.medicines.map((m) => Card(
                child: ListTile(
                  leading: const Icon(Icons.medication_outlined),
                  title: Text(m.name),
                  subtitle: m.notes != null ? Text(m.notes!) : null,
                ),
              )),
        ],
        if (req.notes != null && req.notes!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.sticky_note_2_outlined,
                    size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(child: Text(req.notes!)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        if (validated.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.hourglass_top_rounded, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    req.status == RequestStatus.validated
                        ? t.statusValidated
                        : t.statusUnderReview,
                  ),
                ),
              ],
            ),
          )
        else ...[
          Text(t.response, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...validated.map((r) => _ResponseCard(resp: r)),
        ],
      ],
    );
  }
}

class _ResponseCard extends StatelessWidget {
  final PharmacyResponse resp;
  const _ResponseCard({required this.resp});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_pharmacy_outlined,
                    color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resp.pharmacyName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (resp.pharmacyAddress != null)
              Text(
                resp.pharmacyAddress!,
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
              ),
            Text(
              '${t.phone}: ${resp.pharmacyPhone}',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
            ),
            const Divider(height: 24),
            ...resp.items.map((it) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        it.available
                            ? Icons.check_circle_rounded
                            : Icons.cancel_outlined,
                        color: it.available
                            ? Colors.green
                            : scheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          it.medicineName,
                          style: TextStyle(
                            decoration: it.available
                                ? null
                                : TextDecoration.lineThrough,
                            color: it.available
                                ? null
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (it.available && it.price != null)
                        Text(
                          '${it.price!.toStringAsFixed(0)} MRU',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                )),
            if (resp.additionalInfo != null &&
                resp.additionalInfo!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(resp.additionalInfo!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
