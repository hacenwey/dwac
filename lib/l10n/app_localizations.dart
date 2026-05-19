import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Dwac'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In fr, this message translates to:
  /// **'Votre santé, notre priorité'**
  String get tagline;

  /// No description provided for @selectRole.
  ///
  /// In fr, this message translates to:
  /// **'Je suis...'**
  String get selectRole;

  /// No description provided for @roleCustomer.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get roleCustomer;

  /// No description provided for @roleCustomerDesc.
  ///
  /// In fr, this message translates to:
  /// **'Trouver des médicaments rapidement'**
  String get roleCustomerDesc;

  /// No description provided for @rolePharmacy.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie'**
  String get rolePharmacy;

  /// No description provided for @rolePharmacyDesc.
  ///
  /// In fr, this message translates to:
  /// **'Répondre aux demandes des clients'**
  String get rolePharmacyDesc;

  /// No description provided for @roleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get roleAdmin;

  /// No description provided for @roleAdminDesc.
  ///
  /// In fr, this message translates to:
  /// **'Modérer les demandes'**
  String get roleAdminDesc;

  /// No description provided for @login.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get login;

  /// No description provided for @signup.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get signup;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @name.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get name;

  /// No description provided for @pharmacyName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la pharmacie'**
  String get pharmacyName;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @submit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get submit;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @newRequest.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle demande'**
  String get newRequest;

  /// No description provided for @uploadPrescription.
  ///
  /// In fr, this message translates to:
  /// **'Photo de l\'ordonnance'**
  String get uploadPrescription;

  /// No description provided for @typeMedicines.
  ///
  /// In fr, this message translates to:
  /// **'Saisir les médicaments'**
  String get typeMedicines;

  /// No description provided for @addMedicine.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un médicament'**
  String get addMedicine;

  /// No description provided for @medicineName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du médicament'**
  String get medicineName;

  /// No description provided for @notes.
  ///
  /// In fr, this message translates to:
  /// **'Notes (optionnel)'**
  String get notes;

  /// No description provided for @sendRequest.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get sendRequest;

  /// No description provided for @myRequests.
  ///
  /// In fr, this message translates to:
  /// **'Mes demandes'**
  String get myRequests;

  /// No description provided for @noRequests.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande pour le moment'**
  String get noRequests;

  /// No description provided for @requestStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get requestStatus;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusUnderReview.
  ///
  /// In fr, this message translates to:
  /// **'En cours de traitement'**
  String get statusUnderReview;

  /// No description provided for @statusResponded.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie a répondu'**
  String get statusResponded;

  /// No description provided for @statusValidated.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé'**
  String get statusValidated;

  /// No description provided for @statusRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get statusRejected;

  /// No description provided for @available.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get available;

  /// No description provided for @unavailable.
  ///
  /// In fr, this message translates to:
  /// **'Indisponible'**
  String get unavailable;

  /// No description provided for @pharmacyInbox.
  ///
  /// In fr, this message translates to:
  /// **'Demandes reçues'**
  String get pharmacyInbox;

  /// No description provided for @respondToRequest.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get respondToRequest;

  /// No description provided for @additionalInfo.
  ///
  /// In fr, this message translates to:
  /// **'Information additionnelle'**
  String get additionalInfo;

  /// No description provided for @markAllAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer disponible'**
  String get markAllAvailable;

  /// No description provided for @adminPanel.
  ///
  /// In fr, this message translates to:
  /// **'Panneau d\'administration'**
  String get adminPanel;

  /// No description provided for @pendingValidation.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get pendingValidation;

  /// No description provided for @validateAndSend.
  ///
  /// In fr, this message translates to:
  /// **'Valider et notifier'**
  String get validateAndSend;

  /// No description provided for @rejectResponse.
  ///
  /// In fr, this message translates to:
  /// **'Rejeter'**
  String get rejectResponse;

  /// No description provided for @history.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get history;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @darkMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode sombre'**
  String get darkMode;

  /// No description provided for @french.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @arabic.
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @viewPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Voir la photo'**
  String get viewPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @fromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Depuis la galerie'**
  String get fromGallery;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ requis'**
  String get fieldRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide'**
  String get phoneInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 6 caractères'**
  String get passwordTooShort;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordsDontMatch;

  /// No description provided for @loginFailed.
  ///
  /// In fr, this message translates to:
  /// **'Identifiants incorrects'**
  String get loginFailed;

  /// No description provided for @accountExists.
  ///
  /// In fr, this message translates to:
  /// **'Un compte avec ce numéro existe déjà'**
  String get accountExists;

  /// No description provided for @welcome.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue'**
  String get welcome;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get alreadyHaveAccount;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte ? S\'inscrire'**
  String get noAccount;

  /// No description provided for @requestSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée !'**
  String get requestSent;

  /// No description provided for @responseSent.
  ///
  /// In fr, this message translates to:
  /// **'Réponse envoyée à l\'administrateur'**
  String get responseSent;

  /// No description provided for @responseValidated.
  ///
  /// In fr, this message translates to:
  /// **'Réponse envoyée au client'**
  String get responseValidated;

  /// No description provided for @yes.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In fr, this message translates to:
  /// **'Non'**
  String get no;

  /// No description provided for @ok.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get noNotifications;

  /// No description provided for @request.
  ///
  /// In fr, this message translates to:
  /// **'Demande'**
  String get request;

  /// No description provided for @response.
  ///
  /// In fr, this message translates to:
  /// **'Réponse'**
  String get response;

  /// No description provided for @client.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @from.
  ///
  /// In fr, this message translates to:
  /// **'De'**
  String get from;

  /// No description provided for @to.
  ///
  /// In fr, this message translates to:
  /// **'Vers'**
  String get to;

  /// No description provided for @createdAt.
  ///
  /// In fr, this message translates to:
  /// **'Créée le'**
  String get createdAt;

  /// No description provided for @medicineCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun médicament} =1{1 médicament} other{{count} médicaments}}'**
  String medicineCount(int count);

  /// No description provided for @statTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get statTotal;

  /// No description provided for @statToValidate.
  ///
  /// In fr, this message translates to:
  /// **'À valider'**
  String get statToValidate;

  /// No description provided for @statInProgress.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statInProgress;

  /// No description provided for @statValidated.
  ///
  /// In fr, this message translates to:
  /// **'Validées'**
  String get statValidated;

  /// No description provided for @call.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get call;

  /// No description provided for @whatsapp.
  ///
  /// In fr, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @allOrderAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Tous les médicaments de l\'ordonnance'**
  String get allOrderAvailable;

  /// No description provided for @allMedsAvailableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout disponible'**
  String get allMedsAvailableTitle;

  /// No description provided for @allMedsAvailableOn.
  ///
  /// In fr, this message translates to:
  /// **'Tous les médicaments de l\'ordonnance sont disponibles'**
  String get allMedsAvailableOn;

  /// No description provided for @allMedsAvailableOff.
  ///
  /// In fr, this message translates to:
  /// **'Activez pour confirmer toute l\'ordonnance d\'un coup'**
  String get allMedsAvailableOff;

  /// No description provided for @addressOrArea.
  ///
  /// In fr, this message translates to:
  /// **'Adresse / Zone'**
  String get addressOrArea;

  /// No description provided for @pharmacyAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de la pharmacie'**
  String get pharmacyAddress;

  /// No description provided for @details.
  ///
  /// In fr, this message translates to:
  /// **'Détails'**
  String get details;

  /// No description provided for @submitToAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Soumettre à l\'admin'**
  String get submitToAdmin;

  /// No description provided for @noPendingResponses.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réponse en attente'**
  String get noPendingResponses;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
