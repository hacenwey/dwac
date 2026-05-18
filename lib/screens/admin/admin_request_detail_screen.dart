import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../models/medicine_request.dart';
import '../../models/pharmacy_response.dart';
import '../../services/firebase_service.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/prescription_image.dart';
import '../../widgets/status_chip.dart';

class AdminRequestDetailScreen extends StatelessWidget {
  final String requestId;
  const AdminRequestDetailScreen({super.key, required this.requestId});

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
          final req = (snap.data ?? []).cast<MedicineRequest?>().firstWhere(
                (r) => r?.id == requestId,
                orElse: () => null,
              );
          if (req == null) return Center(child: Text(t.noRequests));
          return StreamBuilder<List<PharmacyResponse>>(
            stream: store.responsesStream,
            initialData: store.getResponses(),
            builder: (context, rsnap) {
              final responses = (rsnap.data ?? [])
                  .where((r) => r.requestId == requestId)
                  .toList()
                ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
              return _Body(req: req, responses: responses);
            },
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final MedicineRequest req;
  final List<PharmacyResponse> responses;
  const _Body({required this.req, required this.responses});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final df = DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
        .add_Hm();
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(req.customerName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                    StatusChip(status: req.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${t.phone}: ${req.customerPhone}',
                    style: TextStyle(
                        color: scheme.onSurfaceVariant, fontSize: 12)),
                if (req.customerAddress != null)
                  Text(req.customerAddress!,
                      style: TextStyle(
                          color: scheme.onSurfaceVariant, fontSize: 12)),
                Text('${t.createdAt} ${df.format(req.createdAt)}',
                    style: TextStyle(
                        color: scheme.onSurfaceVariant, fontSize: 12)),
                const SizedBox(height: 12),
                ContactButtons(phone: req.customerPhone),
              ],
            ),
          ),
        ),
        if (req.prescriptionImagePath != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: PrescriptionImage(pathOrUrl: req.prescriptionImagePath!),
            ),
          ),
        ],
        if (req.medicines.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(t.medicineCount(req.medicines.length),
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          for (final m in req.medicines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.medication_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(m.name)),
                ],
              ),
            ),
        ],
        if (req.notes != null && req.notes!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(req.notes!),
          ),
        ],
        const SizedBox(height: 22),
        Text(
          '${responses.length} ${t.response.toLowerCase()}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (responses.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(t.noPendingResponses,
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        ...responses.map((r) => _ResponseAdminCard(resp: r)),
      ],
    );
  }
}

class _ResponseAdminCard extends StatelessWidget {
  final PharmacyResponse resp;
  const _ResponseAdminCard({required this.resp});

  Future<void> _validate(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.validateAndSend),
        content: Text('${t.pharmacyName}: ${resp.pharmacyName}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.confirm)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await FirebaseService.instance.validateResponse(resp.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.responseValidated)),
    );
  }

  Future<void> _reject(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    await FirebaseService.instance.rejectResponse(resp.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.rejectResponse)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final isPending = resp.status == ResponseStatus.pendingAdmin;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_pharmacy_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(resp.pharmacyName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                ),
                _StatusBadge(status: resp.status),
              ],
            ),
            Text(resp.pharmacyPhone,
                style: TextStyle(
                    color: scheme.onSurfaceVariant, fontSize: 12)),
            if (resp.pharmacyAddress != null)
              Text(resp.pharmacyAddress!,
                  style: TextStyle(
                      color: scheme.onSurfaceVariant, fontSize: 12)),
            const Divider(height: 24),
            ...resp.items.map((it) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        it.available
                            ? Icons.check_circle_rounded
                            : Icons.cancel_outlined,
                        color:
                            it.available ? Colors.green : scheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(it.medicineName)),
                      if (it.available && it.price != null)
                        Text('${it.price!.toStringAsFixed(0)} MRU',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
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
            if (isPending) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _reject(context),
                      icon: const Icon(Icons.close_rounded),
                      label: Text(t.rejectResponse),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _validate(context),
                      icon: const Icon(Icons.send_rounded),
                      label: Text(t.validateAndSend),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ResponseStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    late Color bg;
    late Color fg;
    late String label;
    switch (status) {
      case ResponseStatus.pendingAdmin:
        bg = scheme.tertiaryContainer;
        fg = scheme.onTertiaryContainer;
        label = t.pendingValidation;
        break;
      case ResponseStatus.validated:
        bg = scheme.primaryContainer;
        fg = scheme.onPrimaryContainer;
        label = t.statusValidated;
        break;
      case ResponseStatus.rejected:
        bg = scheme.errorContainer;
        fg = scheme.onErrorContainer;
        label = t.statusRejected;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
