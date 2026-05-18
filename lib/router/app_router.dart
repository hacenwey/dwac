import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/user_role.dart';
import '../providers/auth_provider.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/admin/admin_request_detail_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/role_select_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/customer/new_request_screen.dart';
import '../screens/customer/request_detail_screen.dart';
import '../screens/pharmacy/pharmacy_home_screen.dart';
import '../screens/pharmacy/respond_request_screen.dart';
import '../screens/shared/notifications_screen.dart';
import '../screens/shared/settings_screen.dart';
import '../screens/shared/splash_screen.dart';

GoRouter buildRouter(BuildContext context) {
  final auth = context.read<AuthProvider>();

  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (ctx, state) {
      final loc = state.matchedLocation;
      final isAuthed = auth.isAuthenticated;
      // Public routes — accessible without authentication.
      // Clients use the customer namespace anonymously (phone = identity).
      final isPublic = loc == '/' ||
          loc.startsWith('/role') ||
          loc.startsWith('/login') ||
          loc.startsWith('/signup') ||
          loc.startsWith('/customer');

      if (!isAuthed && !isPublic) return '/';
      // Auth bootstrap (login/signup) only — don't trap anonymous customers.
      if (isAuthed && (loc == '/' ||
          loc.startsWith('/role') ||
          loc.startsWith('/login') ||
          loc.startsWith('/signup'))) {
        switch (auth.role) {
          case UserRole.customer:
            return '/customer';
          case UserRole.pharmacy:
            return '/pharmacy';
          case UserRole.admin:
            return '/admin';
          case null:
            return '/';
        }
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/role', builder: (_, __) => const RoleSelectScreen()),
      GoRoute(
        path: '/login',
        builder: (_, state) {
          final role =
              UserRoleX.fromString(state.uri.queryParameters['role']);
          return LoginScreen(role: role);
        },
      ),
      GoRoute(
        path: '/signup',
        builder: (_, state) {
          final role =
              UserRoleX.fromString(state.uri.queryParameters['role']);
          return SignupScreen(role: role);
        },
      ),

      // Customer
      GoRoute(
        path: '/customer',
        builder: (_, __) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: '/customer/new',
        builder: (_, __) => const NewRequestScreen(),
      ),
      GoRoute(
        path: '/customer/request/:id',
        builder: (_, state) => RequestDetailScreen(
          requestId: state.pathParameters['id']!,
        ),
      ),

      // Pharmacy
      GoRoute(
        path: '/pharmacy',
        builder: (_, __) => const PharmacyHomeScreen(),
      ),
      GoRoute(
        path: '/pharmacy/respond/:id',
        builder: (_, state) => RespondRequestScreen(
          requestId: state.pathParameters['id']!,
        ),
      ),

      // Admin
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: '/admin/request/:id',
        builder: (_, state) => AdminRequestDetailScreen(
          requestId: state.pathParameters['id']!,
        ),
      ),

      // Shared
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
  );
}
