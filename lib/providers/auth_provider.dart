import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';
import '../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseService _svc;
  AppUser? _current;
  late final StreamSubscription<AppUser?> _sub;

  AuthProvider(this._svc) {
    _sub = _svc.authStateChanges().listen((u) {
      _current = u;
      notifyListeners();
    });
  }

  AppUser? get currentUser => _current;
  bool get isAuthenticated => _current != null;
  UserRole? get role => _current?.role;

  Future<AppUser> login(String phone, String password) async {
    final u = await _svc.signIn(phone, password);
    _current = u;
    notifyListeners();
    return u;
  }

  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
    required UserRole role,
    String? address,
  }) async {
    final u = await _svc.signUp(
      name: name,
      phone: phone,
      password: password,
      role: role,
      address: address,
    );
    _current = u;
    notifyListeners();
    return u;
  }

  Future<void> logout() async {
    await _svc.signOut();
    _current = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
