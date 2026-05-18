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
  // Availability per medicine — used when the request already has a structured
  // list of medicines from the customer.
  final Map<int, bool> _avail = {};
  // For photo-only requests, the pharmacy adds available medicines one by
  // one (same UX as the customer's manual entry).
  final List<TextEditingController> _photoMeds = [TextEditingController()];
  // Shortcut for photo requests: when ON, the pharmacy declares the whole
  // prescription available without typing each medicine name.
  bool _photoAllAvailable = false;
  bool _saving = false;
  MedicineRequest? _req;

  void _initFormFor(MedicineRequest req) {
    if (_req?.id == req.id) return;
    _req = req;
    _avail.clear();
    for (var i = 0; i < req.medicines.length; i++) {
      _avail[i] = true;
    }
  }

  @override
  void dispose() {
    _info.dispose();
    for (final c in _photoMeds) {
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
        items.add(MedicineAvailability(
          medicineName: req.medicines[i].name,
          available: _avail[i] ?? true,
        ));
      }
    } else if (_photoAllAvailable) {
      // Shortcut: the pharmacy validates the whole prescription as available
      // without enumerating each item by name.
      items.add(MedicineAvailability(
        medicineName: t.allOrderAvailable,
        available: true,
      ));
    } else {
      // photo prescription: collect the medicines the pharmacy entered.
      for (final c in _photoMeds) {
        final name = c.text.trim();
        if (name.isEmpty) continue;
        items.add(MedicineAvailability(medicineName: name, available: true));
      }
      if (items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.fieldRequired)),
        );
        return;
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
                      horizontal: 14, vertical: 10),
                  child: Row(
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
                            icon: const Icon(Icons.check_circle_outline),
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
                ),
              ),
          ] else ...[
            Card(
              child: SwitchListTile(
                value: _photoAllAvailable,
                onChanged: (v) =>
                    setState(() => _photoAllAvailable = v),
                secondary: const Icon(Icons.done_all_rounded),
                title: Text(t.allMedsAvailableTitle),
                subtitle: Text(
                  _photoAllAvailable
                      ? t.allMedsAvailableOn
                      : t.allMedsAvailableOff,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            if (!_photoAllAvailable) ...[
              const SizedBox(height: 8),
              Text(t.typeMedicines,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (var i = 0; i < _photoMeds.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _photoMeds[i],
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: '${t.medicineName} ${i + 1}',
                            prefixIcon: const Icon(Icons.medication_outlined),
                            isDense: true,
                          ),
                        ),
                      ),
                      if (_photoMeds.length > 1)
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () => setState(() {
                            _photoMeds.removeAt(i).dispose();
                          }),
                        ),
                    ],
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _photoMeds.add(TextEditingController());
                }),
                icon: const Icon(Icons.add_rounded),
                label: Text(t.addMedicine),
              ),
            ],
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
