// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Dwac';

  @override
  String get tagline => 'Votre santé, notre priorité';

  @override
  String get selectRole => 'Je suis...';

  @override
  String get roleCustomer => 'Client';

  @override
  String get roleCustomerDesc => 'Trouver des médicaments rapidement';

  @override
  String get rolePharmacy => 'Pharmacie';

  @override
  String get rolePharmacyDesc => 'Répondre aux demandes des clients';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get roleAdminDesc => 'Modérer les demandes';

  @override
  String get login => 'Connexion';

  @override
  String get signup => 'Créer un compte';

  @override
  String get logout => 'Déconnexion';

  @override
  String get name => 'Nom';

  @override
  String get pharmacyName => 'Nom de la pharmacie';

  @override
  String get phone => 'Téléphone';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get submit => 'Envoyer';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get next => 'Suivant';

  @override
  String get back => 'Retour';

  @override
  String get newRequest => 'Nouvelle demande';

  @override
  String get uploadPrescription => 'Photo de l\'ordonnance';

  @override
  String get typeMedicines => 'Saisir les médicaments';

  @override
  String get addMedicine => 'Ajouter un médicament';

  @override
  String get medicineName => 'Nom du médicament';

  @override
  String get notes => 'Notes (optionnel)';

  @override
  String get sendRequest => 'Envoyer la demande';

  @override
  String get myRequests => 'Mes demandes';

  @override
  String get noRequests => 'Aucune demande pour le moment';

  @override
  String get requestStatus => 'Statut';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusUnderReview => 'En cours de traitement';

  @override
  String get statusResponded => 'Pharmacie a répondu';

  @override
  String get statusValidated => 'Confirmé';

  @override
  String get statusRejected => 'Refusé';

  @override
  String get available => 'Disponible';

  @override
  String get unavailable => 'Indisponible';

  @override
  String get pharmacyInbox => 'Demandes reçues';

  @override
  String get respondToRequest => 'Répondre';

  @override
  String get additionalInfo => 'Information additionnelle';

  @override
  String get markAllAvailable => 'Tout marquer disponible';

  @override
  String get adminPanel => 'Panneau d\'administration';

  @override
  String get pendingValidation => 'À valider';

  @override
  String get validateAndSend => 'Valider et notifier';

  @override
  String get rejectResponse => 'Rejeter';

  @override
  String get history => 'Historique';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get french => 'Français';

  @override
  String get arabic => 'العربية';

  @override
  String get viewPhoto => 'Voir la photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get fromGallery => 'Depuis la galerie';

  @override
  String get fieldRequired => 'Champ requis';

  @override
  String get phoneInvalid => 'Numéro invalide';

  @override
  String get passwordTooShort => 'Au moins 6 caractères';

  @override
  String get passwordsDontMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get loginFailed => 'Identifiants incorrects';

  @override
  String get accountExists => 'Un compte avec ce numéro existe déjà';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get alreadyHaveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get noAccount => 'Pas de compte ? S\'inscrire';

  @override
  String get requestSent => 'Demande envoyée !';

  @override
  String get responseSent => 'Réponse envoyée à l\'administrateur';

  @override
  String get responseValidated => 'Réponse envoyée au client';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get ok => 'OK';

  @override
  String get confirm => 'Confirmer';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'Aucune notification';

  @override
  String get request => 'Demande';

  @override
  String get response => 'Réponse';

  @override
  String get client => 'Client';

  @override
  String get from => 'De';

  @override
  String get to => 'Vers';

  @override
  String get createdAt => 'Créée le';

  @override
  String medicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments',
      one: '1 médicament',
      zero: 'Aucun médicament',
    );
    return '$_temp0';
  }

  @override
  String get statTotal => 'Total';

  @override
  String get statToValidate => 'À valider';

  @override
  String get statInProgress => 'En cours';

  @override
  String get statValidated => 'Validées';

  @override
  String get call => 'Appeler';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get allOrderAvailable => 'Tous les médicaments de l\'ordonnance';

  @override
  String get allMedsAvailableTitle => 'Tout disponible';

  @override
  String get allMedsAvailableOn =>
      'Tous les médicaments de l\'ordonnance sont disponibles';

  @override
  String get allMedsAvailableOff =>
      'Activez pour confirmer toute l\'ordonnance d\'un coup';

  @override
  String get addressOrArea => 'Adresse / Zone';

  @override
  String get pharmacyAddress => 'Adresse de la pharmacie';

  @override
  String get details => 'Détails';

  @override
  String get submitToAdmin => 'Soumettre à l\'admin';

  @override
  String get noPendingResponses => 'Aucune réponse en attente';
}
