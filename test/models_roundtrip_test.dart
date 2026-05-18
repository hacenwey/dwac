import 'package:dwac/models/app_user.dart';
import 'package:dwac/models/medicine_request.dart';
import 'package:dwac/models/notification.dart';
import 'package:dwac/models/pharmacy_response.dart';
import 'package:dwac/models/user_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppUser', () {
    test('roundtrip JSON', () {
      final u = AppUser(
        id: 'u1',
        name: 'Hacen',
        phone: '+22243462626',
        role: UserRole.customer,
        address: 'Nktt',
        passwordHash: 'pbkdf2\$10000\$abc\$def',
        createdAt: DateTime.utc(2026, 5, 18, 12, 0, 0),
      );
      final j = u.toJson();
      final back = AppUser.fromJson(j);
      expect(back.id, u.id);
      expect(back.name, u.name);
      expect(back.phone, u.phone);
      expect(back.role, u.role);
      expect(back.address, u.address);
      expect(back.passwordHash, u.passwordHash);
      expect(back.createdAt.toIso8601String(), u.createdAt.toIso8601String());
    });

    test('UserRole.fromString tolerates unknown / null', () {
      expect(UserRoleX.fromString('admin'), UserRole.admin);
      expect(UserRoleX.fromString('pharmacy'), UserRole.pharmacy);
      expect(UserRoleX.fromString('customer'), UserRole.customer);
      expect(UserRoleX.fromString('something-else'), UserRole.customer);
      expect(UserRoleX.fromString(null), UserRole.customer);
    });
  });

  group('MedicineRequest', () {
    test('roundtrip JSON preserves status + items', () {
      final r = MedicineRequest(
        id: 'r1',
        customerId: '+22243462626',
        customerName: 'Hacen',
        customerPhone: '+22243462626',
        customerAddress: null,
        medicines: [
          MedicineItem(name: 'Paracetamol'),
          MedicineItem(name: 'Doliprane', notes: '500mg'),
        ],
        prescriptionImagePath: 'https://res.cloudinary.com/x/y.jpg',
        notes: 'urgent',
        status: RequestStatus.responded,
        createdAt: DateTime.utc(2026, 5, 18),
      );
      final back = MedicineRequest.fromJson(r.toJson());
      expect(back.medicines.length, 2);
      expect(back.medicines[1].notes, '500mg');
      expect(back.status, RequestStatus.responded);
      expect(back.prescriptionImagePath, isNotNull);
    });

    test('RequestStatus.fromString defaults to pending', () {
      expect(RequestStatusX.fromString('validated'), RequestStatus.validated);
      expect(RequestStatusX.fromString('rejected'), RequestStatus.rejected);
      expect(RequestStatusX.fromString('responded'), RequestStatus.responded);
      expect(RequestStatusX.fromString('underReview'),
          RequestStatus.underReview);
      expect(RequestStatusX.fromString(null), RequestStatus.pending);
      expect(RequestStatusX.fromString('bogus'), RequestStatus.pending);
    });
  });

  group('PharmacyResponse', () {
    test('roundtrip JSON', () {
      final r = PharmacyResponse(
        id: 'p1',
        requestId: 'r1',
        pharmacyId: 'ph1',
        pharmacyName: 'Pharmacie Centrale',
        pharmacyPhone: '+22211111111',
        pharmacyAddress: 'Nktt',
        items: [
          MedicineAvailability(medicineName: 'Doliprane', available: true),
          MedicineAvailability(medicineName: 'Amoxil', available: false),
        ],
        additionalInfo: 'En stock le matin',
        status: ResponseStatus.pendingAdmin,
        createdAt: DateTime.utc(2026, 5, 18),
      );
      final back = PharmacyResponse.fromJson(r.toJson());
      expect(back.items.length, 2);
      expect(back.items.first.available, isTrue);
      expect(back.items.last.available, isFalse);
      expect(back.status, ResponseStatus.pendingAdmin);
    });
  });

  group('AppNotification', () {
    test('roundtrip + markRead', () {
      final n = AppNotification(
        id: 'n1',
        userId: 'u1',
        kind: NotifKind.requestCreated,
        title: 'Nouvelle demande',
        body: 'Test',
        linkRequestId: 'r1',
        createdAt: DateTime.utc(2026, 5, 18),
      );
      expect(n.read, isFalse);
      final read = n.markRead();
      expect(read.read, isTrue);
      final back = AppNotification.fromJson(read.toJson());
      expect(back.read, isTrue);
      expect(back.kind, NotifKind.requestCreated);
      expect(back.linkRequestId, 'r1');
    });
  });
}
