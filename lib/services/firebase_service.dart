import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/app_user.dart';
import '../models/medicine_request.dart';
import '../models/notification.dart';
import '../models/pharmacy_response.dart';
import '../models/user_role.dart';
import 'cloudinary_uploader.dart';
import 'password_hasher.dart';

/// FirebaseService is DWAC's dynamic backend.
///
/// - **Auth** is custom: phone + password verified against the Firestore
///   `users` collection. There is no Firebase Auth; the current session is a
///   local SharedPreferences key (`dwac.session.userId`).
/// - **Data** lives in Firestore (`users`, `requests`, `responses`,
///   `notifications`). Firestore listeners feed an in-memory cache and a set
///   of broadcast streams that the UI screens subscribe to.
/// - **Files** (prescription images) go to Firebase Storage under
///   `prescriptions/{userId}/{requestId}.{ext}`.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  static const _kSessionKey = 'dwac.session.userId';

  final _uuid = const Uuid();
  final _db = FirebaseFirestore.instance;

  SharedPreferences? _prefs;

  // ---- Collections ---------------------------------------------------------
  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _requestsCol =>
      _db.collection('requests');
  CollectionReference<Map<String, dynamic>> get _responsesCol =>
      _db.collection('responses');
  CollectionReference<Map<String, dynamic>> get _notifsCol =>
      _db.collection('notifications');

  // ---- In-memory cache + broadcast streams --------------------------------
  List<AppUser> _users = [];
  List<MedicineRequest> _requests = [];
  List<PharmacyResponse> _responses = [];
  List<AppNotification> _notifications = [];

  final _usersCtrl = StreamController<List<AppUser>>.broadcast();
  final _requestsCtrl = StreamController<List<MedicineRequest>>.broadcast();
  final _responsesCtrl = StreamController<List<PharmacyResponse>>.broadcast();
  final _notifsCtrl = StreamController<List<AppNotification>>.broadcast();
  final _authCtrl = StreamController<AppUser?>.broadcast();

  Stream<List<AppUser>> get usersStream => _usersCtrl.stream;
  Stream<List<MedicineRequest>> get requestsStream => _requestsCtrl.stream;
  Stream<List<PharmacyResponse>> get responsesStream => _responsesCtrl.stream;
  Stream<List<AppNotification>> get notificationsStream => _notifsCtrl.stream;
  Stream<AppUser?> authStateChanges() => _authCtrl.stream;

  final List<StreamSubscription<dynamic>> _subs = [];

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _attachListeners();
    // Emit current session on startup so AuthProvider can hydrate.
    final uid = _prefs!.getString(_kSessionKey);
    if (uid != null) {
      // Defer until the users listener has at least had a chance to fire.
      Future<void>.delayed(const Duration(milliseconds: 50), () async {
        final u = findUserById(uid) ?? await fetchUserById(uid);
        _authCtrl.add(u);
      });
    } else {
      _authCtrl.add(null);
    }
  }

  void _attachListeners() {
    if (_subs.isNotEmpty) return;
    _subs.add(_usersCol.snapshots().listen((snap) {
      _users = snap.docs.map(_userFromDoc).toList();
      _usersCtrl.add(_users);
    }));
    _subs.add(_requestsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      _requests = snap.docs.map(_requestFromDoc).toList();
      _requestsCtrl.add(_requests);
    }));
    _subs.add(_responsesCol.snapshots().listen((snap) {
      _responses = snap.docs.map(_responseFromDoc).toList();
      _responsesCtrl.add(_responses);
    }));
    _subs.add(_notifsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      _notifications = snap.docs.map(_notifFromDoc).toList();
      _notifsCtrl.add(_notifications);
    }));
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
  }

  // =========================================================================
  // Custom Auth (phone + password against Firestore `users`)
  // =========================================================================

  String? get currentUserId => _prefs?.getString(_kSessionKey);

  String _normalizePhone(String phone) =>
      phone.trim().replaceAll(RegExp(r'\s+'), '');

  Future<AppUser> signIn(String phone, String password) async {
    final p = _normalizePhone(phone);
    final query =
        await _usersCol.where('phone', isEqualTo: p).limit(1).get();
    if (query.docs.isEmpty) throw const AuthException('loginFailed');
    final doc = query.docs.first;
    final data = doc.data();
    final hash = data['passwordHash'] as String?;
    if (hash == null || !PasswordHasher.verify(password, hash)) {
      throw const AuthException('loginFailed');
    }
    await _prefs!.setString(_kSessionKey, doc.id);
    final user = _userFromDoc(doc);
    _authCtrl.add(user);
    return user;
  }

  Future<AppUser> signUp({
    required String name,
    required String phone,
    required String password,
    required UserRole role,
    String? address,
  }) async {
    final p = _normalizePhone(phone);
    final existing =
        await _usersCol.where('phone', isEqualTo: p).limit(1).get();
    if (existing.docs.isNotEmpty) {
      throw const AuthException('accountExists');
    }
    final id = _uuid.v4();
    final hash = PasswordHasher.hash(password);
    final user = AppUser(
      id: id,
      name: name.trim(),
      phone: p,
      role: role,
      address: address,
      passwordHash: hash,
      createdAt: DateTime.now(),
    );
    await _usersCol.doc(id).set({
      'id': id,
      'name': user.name,
      'phone': user.phone,
      'role': role.value,
      'address': address,
      'passwordHash': hash,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _prefs!.setString(_kSessionKey, id);
    _authCtrl.add(user);
    return user;
  }

  Future<void> signOut() async {
    await _prefs!.remove(_kSessionKey);
    _authCtrl.add(null);
  }

  // =========================================================================
  // Users
  // =========================================================================

  List<AppUser> getUsers() => List.unmodifiable(_users);

  AppUser? findUserById(String id) {
    for (final u in _users) {
      if (u.id == id) return u;
    }
    return null;
  }

  Future<AppUser?> fetchUserById(String id) async {
    final doc = await _usersCol.doc(id).get();
    if (!doc.exists) return null;
    return _userFromDoc(doc);
  }

  AppUser _userFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    return AppUser(
      id: doc.id,
      name: d['name'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      role: UserRoleX.fromString(d['role'] as String?),
      address: d['address'] as String?,
      passwordHash: d['passwordHash'] as String? ?? '',
      createdAt: _ts(d['createdAt']) ?? DateTime.now(),
    );
  }

  // =========================================================================
  // Requests
  // =========================================================================

  List<MedicineRequest> getRequests() => List.unmodifiable(_requests);

  Future<MedicineRequest> createRequest(MedicineRequest req) async {
    final data = req.toJson()
      ..['createdAt'] = Timestamp.fromDate(req.createdAt);
    await _requestsCol.doc(req.id).set(data);

    final pharmacies =
        _users.where((u) => u.role == UserRole.pharmacy).toList();
    for (final p in pharmacies) {
      await pushNotification(AppNotification(
        id: _uuid.v4(),
        userId: p.id,
        kind: NotifKind.requestCreated,
        title: 'Nouvelle demande',
        body:
            '${req.customerName} demande ${req.medicines.length} médicament(s)',
        linkRequestId: req.id,
        createdAt: DateTime.now(),
      ));
    }
    return req;
  }

  Future<void> updateRequestStatus(
      String requestId, RequestStatus status) async {
    await _requestsCol.doc(requestId).update({'status': status.value});
  }

  MedicineRequest _requestFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = Map<String, dynamic>.from(doc.data() ?? const {});
    d['id'] = doc.id;
    d['createdAt'] = (_ts(d['createdAt']) ?? DateTime.now()).toIso8601String();
    return MedicineRequest.fromJson(d);
  }

  // =========================================================================
  // Responses
  // =========================================================================

  List<PharmacyResponse> getResponses() => List.unmodifiable(_responses);

  List<PharmacyResponse> responsesForRequest(String requestId) =>
      _responses.where((r) => r.requestId == requestId).toList();

  Future<PharmacyResponse> createResponse(PharmacyResponse resp) async {
    final data = resp.toJson()
      ..['createdAt'] = Timestamp.fromDate(resp.createdAt);
    await _responsesCol.doc(resp.id).set(data);
    await updateRequestStatus(resp.requestId, RequestStatus.responded);

    final admins = _users.where((u) => u.role == UserRole.admin).toList();
    for (final a in admins) {
      await pushNotification(AppNotification(
        id: _uuid.v4(),
        userId: a.id,
        kind: NotifKind.responseReceived,
        title: 'Nouvelle réponse',
        body: '${resp.pharmacyName} a répondu à une demande',
        linkRequestId: resp.requestId,
        createdAt: DateTime.now(),
      ));
    }
    return resp;
  }

  Future<void> updateResponseStatus(String id, ResponseStatus status) async {
    await _responsesCol.doc(id).update({'status': status.value});
  }

  Future<void> validateResponse(String responseId) async {
    final docSnap = await _responsesCol.doc(responseId).get();
    if (!docSnap.exists) return;
    final resp = _responseFromDoc(docSnap)
        .copyWith(status: ResponseStatus.validated);
    await _responsesCol.doc(responseId).update({
      'status': ResponseStatus.validated.value,
    });
    await updateRequestStatus(resp.requestId, RequestStatus.validated);

    final reqDoc = await _requestsCol.doc(resp.requestId).get();
    if (!reqDoc.exists) return;
    final req = _requestFromDoc(reqDoc);
    await pushNotification(AppNotification(
      id: _uuid.v4(),
      userId: req.customerId,
      kind: NotifKind.responseValidated,
      title: 'Réponse confirmée',
      body:
          '${resp.pharmacyName} : votre demande a été traitée. Touchez pour voir les détails.',
      linkRequestId: req.id,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> rejectResponse(String responseId) =>
      updateResponseStatus(responseId, ResponseStatus.rejected);

  PharmacyResponse _responseFromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = Map<String, dynamic>.from(doc.data() ?? const {});
    d['id'] = doc.id;
    d['createdAt'] = (_ts(d['createdAt']) ?? DateTime.now()).toIso8601String();
    return PharmacyResponse.fromJson(d);
  }

  // =========================================================================
  // Notifications
  // =========================================================================

  List<AppNotification> getNotifications() =>
      List.unmodifiable(_notifications);

  List<AppNotification> notificationsFor(String userId) =>
      _notifications.where((n) => n.userId == userId).toList();

  Future<void> pushNotification(AppNotification n) async {
    final data = n.toJson()
      ..['createdAt'] = Timestamp.fromDate(n.createdAt);
    await _notifsCol.doc(n.id).set(data);
  }

  Future<void> markNotificationRead(String id) async {
    await _notifsCol.doc(id).update({'read': true});
  }

  AppNotification _notifFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = Map<String, dynamic>.from(doc.data() ?? const {});
    d['id'] = doc.id;
    d['createdAt'] = (_ts(d['createdAt']) ?? DateTime.now()).toIso8601String();
    return AppNotification.fromJson(d);
  }

  // =========================================================================
  // Storage (prescription images) — Cloudinary
  // =========================================================================

  /// Uploads [file] to Cloudinary (unsigned preset) and returns the secure
  /// HTTPS URL. The Cloudinary asset lives under
  /// `prescriptions/<userId>/<requestId>`.
  Future<String> uploadPrescription({
    required String userId,
    required String requestId,
    required File file,
  }) {
    return CloudinaryUploader.instance.uploadImage(
      file: file,
      userId: userId,
      publicId: requestId,
    );
  }

  // =========================================================================
  // Settings (UI prefs, kept local)
  // =========================================================================

  String? get savedLocale => _prefs?.getString('dwac.locale');
  Future<void> setLocale(String code) =>
      _prefs!.setString('dwac.locale', code);

  String? get savedThemeMode => _prefs?.getString('dwac.themeMode');
  Future<void> setThemeMode(String mode) =>
      _prefs!.setString('dwac.themeMode', mode);

  // =========================================================================
  // Anonymous guest profile (clients use the app without an account; their
  // phone number identifies them across visits on the same device).
  // =========================================================================

  String? get guestPhone => _prefs?.getString('dwac.guestPhone');

  Future<void> saveGuestPhone(String phone) async {
    await _prefs!.setString('dwac.guestPhone', phone);
  }

  Future<void> clearGuestProfile() async {
    await _prefs!.remove('dwac.guestPhone');
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  DateTime? _ts(Object? v) {
    if (v == null) return null;
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }
}

class AuthException implements Exception {
  final String code;
  const AuthException(this.code);
  @override
  String toString() => 'AuthException($code)';
}
