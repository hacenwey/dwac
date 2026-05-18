enum ResponseStatus { pendingAdmin, validated, rejected }

extension ResponseStatusX on ResponseStatus {
  String get value => name;
  static ResponseStatus fromString(String? v) {
    switch (v) {
      case 'validated': return ResponseStatus.validated;
      case 'rejected': return ResponseStatus.rejected;
      case 'pendingAdmin':
      default: return ResponseStatus.pendingAdmin;
    }
  }
}

class MedicineAvailability {
  final String medicineName;
  final bool available;
  final double? price;
  final String? note;

  MedicineAvailability({
    required this.medicineName,
    required this.available,
    this.price,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'medicineName': medicineName,
        'available': available,
        'price': price,
        'note': note,
      };

  factory MedicineAvailability.fromJson(Map<String, dynamic> j) =>
      MedicineAvailability(
        medicineName: j['medicineName'] as String,
        available: j['available'] as bool,
        price: (j['price'] as num?)?.toDouble(),
        note: j['note'] as String?,
      );
}

class PharmacyResponse {
  final String id;
  final String requestId;
  final String pharmacyId;
  final String pharmacyName;
  final String pharmacyPhone;
  final String? pharmacyAddress;
  final List<MedicineAvailability> items;
  final String? additionalInfo;
  final ResponseStatus status;
  final DateTime createdAt;

  PharmacyResponse({
    required this.id,
    required this.requestId,
    required this.pharmacyId,
    required this.pharmacyName,
    required this.pharmacyPhone,
    this.pharmacyAddress,
    required this.items,
    this.additionalInfo,
    required this.status,
    required this.createdAt,
  });

  PharmacyResponse copyWith({ResponseStatus? status}) => PharmacyResponse(
        id: id,
        requestId: requestId,
        pharmacyId: pharmacyId,
        pharmacyName: pharmacyName,
        pharmacyPhone: pharmacyPhone,
        pharmacyAddress: pharmacyAddress,
        items: items,
        additionalInfo: additionalInfo,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestId': requestId,
        'pharmacyId': pharmacyId,
        'pharmacyName': pharmacyName,
        'pharmacyPhone': pharmacyPhone,
        'pharmacyAddress': pharmacyAddress,
        'items': items.map((i) => i.toJson()).toList(),
        'additionalInfo': additionalInfo,
        'status': status.value,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PharmacyResponse.fromJson(Map<String, dynamic> j) => PharmacyResponse(
        id: j['id'] as String,
        requestId: j['requestId'] as String,
        pharmacyId: j['pharmacyId'] as String,
        pharmacyName: j['pharmacyName'] as String,
        pharmacyPhone: j['pharmacyPhone'] as String,
        pharmacyAddress: j['pharmacyAddress'] as String?,
        items: (j['items'] as List)
            .map((e) => MedicineAvailability.fromJson(e as Map<String, dynamic>))
            .toList(),
        additionalInfo: j['additionalInfo'] as String?,
        status: ResponseStatusX.fromString(j['status'] as String?),
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
