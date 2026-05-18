enum RequestStatus {
  pending,        // submitted by customer, not yet seen
  underReview,    // pharmacies notified, awaiting responses
  responded,      // at least one pharmacy responded, awaiting admin
  validated,      // admin validated, customer notified
  rejected,       // admin rejected
}

extension RequestStatusX on RequestStatus {
  String get value => name;
  static RequestStatus fromString(String? v) {
    switch (v) {
      case 'underReview': return RequestStatus.underReview;
      case 'responded': return RequestStatus.responded;
      case 'validated': return RequestStatus.validated;
      case 'rejected': return RequestStatus.rejected;
      case 'pending':
      default: return RequestStatus.pending;
    }
  }
}

class MedicineItem {
  final String name;
  final String? notes;
  MedicineItem({required this.name, this.notes});

  Map<String, dynamic> toJson() => {'name': name, 'notes': notes};
  factory MedicineItem.fromJson(Map<String, dynamic> j) =>
      MedicineItem(name: j['name'] as String, notes: j['notes'] as String?);
}

class MedicineRequest {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String? customerAddress;
  final List<MedicineItem> medicines;
  final String? prescriptionImagePath;
  final String? notes;
  final RequestStatus status;
  final DateTime createdAt;

  MedicineRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.customerAddress,
    required this.medicines,
    this.prescriptionImagePath,
    this.notes,
    required this.status,
    required this.createdAt,
  });

  MedicineRequest copyWith({RequestStatus? status}) => MedicineRequest(
        id: id,
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        customerAddress: customerAddress,
        medicines: medicines,
        prescriptionImagePath: prescriptionImagePath,
        notes: notes,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerAddress': customerAddress,
        'medicines': medicines.map((m) => m.toJson()).toList(),
        'prescriptionImagePath': prescriptionImagePath,
        'notes': notes,
        'status': status.value,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MedicineRequest.fromJson(Map<String, dynamic> j) => MedicineRequest(
        id: j['id'] as String,
        customerId: j['customerId'] as String,
        customerName: j['customerName'] as String,
        customerPhone: j['customerPhone'] as String,
        customerAddress: j['customerAddress'] as String?,
        medicines: (j['medicines'] as List)
            .map((e) => MedicineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        prescriptionImagePath: j['prescriptionImagePath'] as String?,
        notes: j['notes'] as String?,
        status: RequestStatusX.fromString(j['status'] as String?),
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
