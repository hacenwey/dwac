import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'router/app_router.dart';
import 'services/firebase_service.dart';
import 'theme/app_theme.dart';

/// When true, the app routes every Firestore + Storage call through the local
/// Firebase emulators (firebase.json), so it can run without a real Firebase
/// Cloud project. Set to false (or guard on kReleaseMode) once you've run
/// `flutterfire configure` against a real project.
const bool kUseEmulators = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kUseEmulators) {
    final host = _emulatorHost();
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
  }

  await FirebaseService.instance.init();
  runApp(const DwacApp());
}

String _emulatorHost() {
  // Android emulator can't reach the host machine on `localhost`; it must go
  // through the special 10.0.2.2 alias. Every other target (web, iOS sim,
  // desktop) uses plain 127.0.0.1.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return '10.0.2.2';
  }
  return '127.0.0.1';
}

class DwacApp extends StatelessWidget {
  const DwacApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(FirebaseService.instance),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(FirebaseService.instance),
        ),
      ],
      child: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final router = buildRouter(context);

    return MaterialApp.router(
      title: 'Dwac',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(locale: settings.locale),
      darkTheme: AppTheme.dark(locale: settings.locale),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
