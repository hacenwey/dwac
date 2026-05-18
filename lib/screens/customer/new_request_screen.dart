import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/app_localizations.dart';
import '../../models/medicine_request.dart';
import '../../services/firebase_service.dart';

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _contactForm = GlobalKey<FormState>();
  final _medsForm = GlobalKey<FormState>();

  final _phone = TextEditingController();
  final _notes = TextEditingController();
  final List<TextEditingController> _meds = [TextEditingController()];

  String? _imagePath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    // Prefill phone from previously-saved guest profile so returning clients
    // don't have to re-type their number.
    _phone.text = FirebaseService.instance.guestPhone ?? '';
  }

  @override
  void dispose() {
    _tab.dispose();
    _phone.dispose();
    _notes.dispose();
    for (final c in _meds) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final img = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (img == null) return;
      setState(() => _imagePath = img.path);
    } catch (_) {
      // ignore picker errors on platforms without camera
    }
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;
    final isPhoto = _tab.index == 0;

    if (!(_contactForm.currentState?.validate() ?? false)) return;

    final meds = <MedicineItem>[];
    if (isPhoto) {
      if (_imagePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.uploadPrescription)),
        );
        return;
      }
    } else {
      if (!(_medsForm.currentState?.validate() ?? false)) return;
      for (final c in _meds) {
        if (c.text.trim().isNotEmpty) {
          meds.add(MedicineItem(name: c.text.trim()));
        }
      }
      if (meds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t.fieldRequired)),
        );
        return;
      }
    }

    setState(() => _saving = true);
    final id = const Uuid().v4();
    final phone = _phone.text.trim().replaceAll(RegExp(r'\s+'), '');

    // Persist the guest phone so subsequent visits land on this client's
    // request list without re-typing it.
    await FirebaseService.instance.saveGuestPhone(phone);

    String? imageUrl;
    if (isPhoto && _imagePath != null) {
      try {
        imageUrl = await FirebaseService.instance.uploadPrescription(
          // Anonymous client: bucket by phone number for easy lookup later.
          userId: phone,
          requestId: id,
          file: File(_imagePath!),
        );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Upload failed: $e'),
              duration: const Duration(seconds: 8),
            ),
          );
        }
        setState(() => _saving = false);
        return;
      }
    }

    final req = MedicineRequest(
      id: id,
      customerId: phone, // phone doubles as the client identifier
      customerName: phone, // no separate name field — phone shown to pharmacy/admin
      customerPhone: phone,
      customerAddress: null,
      medicines: meds,
      prescriptionImagePath: imageUrl,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      status: RequestStatus.underReview,
      createdAt: DateTime.now(),
    );
    await FirebaseService.instance.createRequest(req);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t.requestSent),
        duration: const Duration(seconds: 4),
      ),
    );
    // Land on the customer "my requests" page, now filtered by their phone.
    context.go('/customer');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.newRequest)),
      body: Column(
        children: [
          _PhoneCard(formKey: _contactForm, phoneCtl: _phone, t: t),
          TabBar(
            controller: _tab,
            tabs: [
              Tab(text: t.uploadPrescription, icon: const Icon(Icons.image_outlined)),
              Tab(text: t.typeMedicines, icon: const Icon(Icons.edit_note)),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _buildPhotoTab(t),
                _buildManualTab(t),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(t.sendRequest),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoTab(AppLocalizations t) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 4 / 5,
            child: Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: scheme.outlineVariant,
                  style: _imagePath == null
                      ? BorderStyle.solid
                      : BorderStyle.none,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _imagePath == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long_outlined,
                            size: 64, color: scheme.onSurfaceVariant),
                        const SizedBox(height: 12),
                        Text(
                          t.uploadPrescription,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    )
                  : Image.file(File(_imagePath!), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(t.takePhoto),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(t.fromGallery),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _notes,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: t.notes,
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualTab(AppLocalizations t) {
    return Form(
      key: _medsForm,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (var i = 0; i < _meds.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _meds[i],
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: '${t.medicineName} ${i + 1}',
                        prefixIcon: const Icon(Icons.medication_outlined),
                      ),
                      validator: (v) {
                        if (i == 0 && (v == null || v.trim().isEmpty)) {
                          return t.fieldRequired;
                        }
                        return null;
                      },
                    ),
                  ),
                  if (_meds.length > 1)
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => setState(() {
                        _meds.removeAt(i).dispose();
                      }),
                    ),
                ],
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _meds.add(TextEditingController());
            }),
            icon: const Icon(Icons.add_rounded),
            label: Text(t.addMedicine),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _notes,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: t.notes,
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController phoneCtl;
  final AppLocalizations t;
  const _PhoneCard({
    required this.formKey,
    required this.phoneCtl,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Form(
        key: formKey,
        child: TextFormField(
          controller: phoneCtl,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: t.phone,
            prefixIcon: const Icon(Icons.phone_outlined),
            isDense: true,
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return t.fieldRequired;
            if (v.trim().length < 7) return t.phoneInvalid;
            return null;
          },
        ),
      ),
    );
  }
}
