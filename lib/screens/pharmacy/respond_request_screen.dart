import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/app_localizations.dart';
import '../../models/medicine_request.dart';
import '../../models/pharmacy_response.dart';
import '../../providers/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/prescription_image.dart';

class RespondRequestScreen extends StatefulWidget {
  final String requestId;
  const RespondRequestScreen({super.key, required this.requestId});

  @override
  State<RespondRequestScreen> createState() => _RespondRequestScreenState();
}

class _RespondRequestScreenState extends State<RespondRequestScreen> {
  final _info = TextEditingController();
  final Map<int, bool> _avail = {};
  final Map<int, TextEditingController> _prices = {};
  final TextEditingController _customMedNames = TextEditingController();
  bool _saving = false;
  MedicineRequest? _req;

  void _initFormFor(MedicineRequest req) {
    if (_req?.id == req.id) return;
    _req = req;
    _avail.clear();
    for (final c in _prices.values) {
      c.dispose();
    }
    _prices.clear();
    for (var i = 0; i < req.medicines.length; i++) {
      _avail[i] = true;
      _prices[i] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _info.dispose();
    _customMedNames.dispose();
    for (final c in _prices.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;
    final req = _req;
    if (req == null) return;
    final user = context.read<AuthProvider>().currentUser!;

    final items = <MedicineAvailability>[];
    if (req.medicines.isNotEmpty) {
      for (var i = 0; i < req.medicines.length; i++) {
        final priceStr = _prices[i]?.text.trim();
        final price = priceStr == null || priceStr.isEmpty
            ? null
            : double.tryParse(priceStr.replaceAll(',', '.'));
        items.add(MedicineAvailability(
          medicineName: req.medicines[i].name,
          available: _avail[i] ?? true,
          price: price,
        ));
      }
    } else {
      // photo prescription: pharmacy lists what they can provide
      final raw = _customMedNames.text.trim();
      if (raw.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.fieldRequired)),
        );
        return;
      }
      for (final line in raw.split('\n')) {
        final name = line.trim();
        if (name.isEmpty) continue;
        items.add(MedicineAvailability(medicineName: name, available: true));
      }
    }

    setState(() => _saving = true);
    final resp = PharmacyResponse(
      id: const Uuid().v4(),
      requestId: req.id,
      pharmacyId: user.id,
      pharmacyName: user.name,
      pharmacyPhone: user.phone,
      pharmacyAddress: user.address,
      items: items,
      additionalInfo: _info.text.trim().isEmpty ? null : _info.text.trim(),
      status: ResponseStatus.pendingAdmin,
      createdAt: DateTime.now(),
    );
    await FirebaseService.instance.createResponse(resp);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.responseSent)),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return StreamBuilder<List<MedicineRequest>>(
      stream: FirebaseService.instance.requestsStream,
      initialData: FirebaseService.instance.getRequests(),
      builder: (context, snap) {
        final reqs = snap.data ?? [];
        final found = reqs.cast<MedicineRequest?>().firstWhere(
              (r) => r?.id == widget.requestId,
              orElse: () => null,
            );
        if (found == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        _initFormFor(found);
        return _buildScaffold(t, scheme, found);
      },
    );
  }

  Widget _buildScaffold(
      AppLocalizations t, ColorScheme scheme, MedicineRequest req) {
    return Scaffold(
      appBar: AppBar(title: Text(t.respondToRequest)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.person_outline, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(req.customerName,
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                      if (req.customerAddress != null)
                        Text(req.customerAddress!,
                            style: TextStyle(
                                color: scheme.onSurfaceVariant,
                                fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (req.prescriptionImagePath != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 4 / 5,
                child:
                    PrescriptionImage(pathOrUrl: req.prescriptionImagePath!),
              ),
            ),
          ],
          if (req.notes != null && req.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.sticky_note_2_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(req.notes!)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (req.medicines.isNotEmpty) ...[
            Row(
              children: [
                Text(
                  t.medicineCount(req.medicines.length),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => setState(() {
                    for (var i = 0; i < req.medicines.length; i++) {
                      _avail[i] = true;
                    }
                  }),
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: Text(t.markAllAvailable),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < req.medicines.length; i++)
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              req.medicines[i].name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          SegmentedButton<bool>(
                            segments: [
                              ButtonSegment(
                                value: true,
                                label: Text(t.available),
                                icon:
                                    const Icon(Icons.check_circle_outline),
                              ),
                              ButtonSegment(
                                value: false,
                                label: Text(t.unavailable),
                                icon: const Icon(Icons.cancel_outlined),
                              ),
                            ],
                            selected: {_avail[i] ?? true},
                            onSelectionChanged: (s) => setState(() {
                              _avail[i] = s.first;
                            }),
                            showSelectedIcon: false,
                            style: const ButtonStyle(
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                      if (_avail[i] ?? true)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextField(
                            controller: _prices[i],
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Prix (MRU)',
                              prefixIcon:
                                  const Icon(Icons.payments_outlined),
                              isDense: true,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ] else ...[
            Text(t.typeMedicines,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _customMedNames,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: '${t.medicineName} (un par ligne)',
                alignLabelWithHint: true,
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _info,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: t.additionalInfo,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(t.submitToAdmin),
          ),
        ],
      ),
    );
  }
}
