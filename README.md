# DWAC

DWAC est une application Flutter qui connecte les clients aux pharmacies en
Mauritanie. Backend : **Firestore + Storage**, **auth custom** par
téléphone + mot de passe (sans Firebase Auth).

## Fonctionnalités

- **3 rôles** avec navigation conditionnelle : Client, Pharmacie, Admin.
- **Auth custom téléphone + mot de passe** stockée dans la collection
  Firestore `users` avec un hash PBKDF2-HMAC-SHA256 + salt aléatoire.
- **Session locale** persistée via `SharedPreferences` (clé
  `dwac.session.userId`).
- **Demande médicament** : photo d'ordonnance (uploadée sur Firebase
  Storage) ou saisie manuelle multi-items.
- **Temps réel** via les listeners Firestore (`snapshots()`).
- **Modération admin** : seul l'admin valide ou rejette une réponse pharmacie
  avant que le client soit notifié.
- **Notifications in-app** stockées dans Firestore par destinataire.
- **i18n** Français / Arabe avec support RTL complet.
- **Material 3** clair / sombre / auto.

## Modèle d'authentification

L'app n'utilise **pas Firebase Auth**. Le flux est entièrement custom :

```
signUp(name, phone, password, role)
  ├─ check qu'aucun doc users/{?} n'a déjà ce phone
  ├─ hash = PBKDF2-HMAC-SHA256(password, salt, 10 000 it.)
  ├─ écrire users/{uuid} = { phone, name, role, passwordHash, … }
  └─ stocker uuid dans SharedPreferences → session active

signIn(phone, password)
  ├─ query users where phone == phone
  ├─ PasswordHasher.verify(password, doc.passwordHash) en temps constant
  └─ stocker doc.id dans SharedPreferences → session active

signOut()
  └─ remove SharedPreferences key
```

Le `passwordHash` est au format `pbkdf2$<iterations>$<salt_b64>$<hash_b64>`
(voir [lib/services/password_hasher.dart](lib/services/password_hasher.dart)).

### Limite à connaître

Sans Firebase Auth, `request.auth` est toujours `null` dans les règles
Firestore : impossible de gérer des permissions par utilisateur côté serveur.
Les règles livrées ([firestore.rules](firestore.rules),
[storage.rules](storage.rules)) sont donc **permissives** — adaptées à un
prototype, à durcir avant production :

- **Option 1 (recommandée)** : déplacer `signIn` / `signUp` dans une Cloud
  Function qui émet un *Firebase custom token*. Le client signe avec ce
  token via `signInWithCustomToken`, et les règles peuvent enfin utiliser
  `request.auth.uid`.
- **Option 2** : faire passer toutes les écritures par des Cloud Functions
  *callable* qui valident l'identité avant d'écrire.

## Setup Firebase

```bash
# 1. Outils
dart pub global activate flutterfire_cli
npm install -g firebase-tools
firebase login

# 2. Créer / sélectionner un projet sur https://console.firebase.google.com
flutterfire configure
# → écrit lib/firebase_options.dart et android/app/google-services.json

# 3. Activer dans la console Firebase :
#    - Firestore Database (mode Production)
#    - Storage
#    L'onglet Authentication peut rester désactivé.

# 4. Déployer les règles + index :
firebase deploy --only firestore:rules,firestore:indexes,storage
```

### Premier admin

Comme il n'y a pas de "compte admin" prédéfini :

1. Lancer l'app, inscrire un compte normal via l'écran d'inscription.
2. Console Firestore → `users/<uid>` → changer `role: "customer"` →
   `role: "admin"`.
3. Se déconnecter / reconnecter dans l'app pour rafraîchir le rôle.

Idem pour promouvoir en `pharmacy`.

## Lancer

```bash
flutter pub get
flutter gen-l10n
flutter run            # device / émulateur Android ou iOS
# ou
flutter run -d chrome  # web
```

## Architecture

```
lib/
├── main.dart                      # init Firebase Core + providers
├── firebase_options.dart          # généré par flutterfire configure
├── router/app_router.dart         # go_router avec redirect rôle
├── theme/app_theme.dart           # Material 3 + Google Fonts
├── l10n/                          # app_fr.arb, app_ar.arb + generated
├── models/                        # AppUser, MedicineRequest, PharmacyResponse, Notification
├── providers/
│   ├── auth_provider.dart         # wrap FirebaseService.authStateChanges()
│   └── settings_provider.dart     # locale + ThemeMode (SharedPreferences)
├── services/
│   ├── firebase_service.dart      # backend unique : auth custom + Firestore + Storage
│   └── password_hasher.dart       # PBKDF2-HMAC-SHA256, vérif temps constant
├── widgets/                       # AppLogo, StatusChip, EmptyState, PrescriptionImage
└── screens/
    ├── auth/                      # role select, login, signup
    ├── customer/                  # home, new request, request detail
    ├── pharmacy/                  # inbox, respond
    ├── admin/                     # moderation, request detail (validate/reject)
    └── shared/                    # splash, notifications, settings

firestore.rules                    # règles dev permissives + doc upgrade
storage.rules                      # règles Storage (size + content-type)
firebase.json + firestore.indexes.json
```

## Modèle Firestore

```
users/{uuid}        { name, phone, role, address?,
                      passwordHash, createdAt }

requests/{id}       { customerId, customerName, customerPhone,
                      customerAddress?, medicines:[{name,notes?}],
                      prescriptionImagePath?  (URL Storage),
                      notes?, status, createdAt }

responses/{id}      { requestId, pharmacyId, pharmacyName,
                      pharmacyPhone, pharmacyAddress?,
                      items:[{medicineName,available,price?,note?}],
                      additionalInfo?, status, createdAt }

notifications/{id}  { userId, kind, title, body,
                      linkRequestId?, read, createdAt }
```

## Permissions Android

`AndroidManifest.xml` déclare `INTERNET`, `CAMERA`, `READ_MEDIA_IMAGES`
(plus `READ_EXTERNAL_STORAGE` pour API ≤ 32). `minSdk` ≥ 21 (Cloud
Firestore).

## Vérifications

```bash
flutter analyze   # 0 issues
flutter test      # smoke
```
