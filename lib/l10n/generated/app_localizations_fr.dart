// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'PlayZone';

  @override
  String get languageTooltip => 'Changer de langue';

  @override
  String get languageItalian => 'Italien';

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageSpanish => 'Espagnol';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageGerman => 'Allemand';

  @override
  String get createEvent => 'CRÉER';

  @override
  String get mapTab => 'Carte';

  @override
  String get eventsTab => 'Événements';

  @override
  String get profileTab => 'Profil';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get closeAction => 'Fermer';

  @override
  String get deleteAction => 'Supprimer';

  @override
  String get sportAll => 'Tous';

  @override
  String get sportFootball => 'Football';

  @override
  String get sportTennis => 'Tennis';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportBasketball => 'Basket-ball';

  @override
  String get sportVolleyball => 'Volley-ball';

  @override
  String get sportVideoGames => 'Jeux vidéo';

  @override
  String get sportOther => 'Autre';

  @override
  String get levelBeginner => 'Débutant';

  @override
  String get levelAmateur => 'Amateur';

  @override
  String get levelCompetitive => 'Compétitif';

  @override
  String eventLevelValue(String level) {
    return 'Niveau : $level';
  }

  @override
  String get authLoginSubtitle => 'Connectez-vous pour jouer';

  @override
  String get authRegisterSubtitle => 'Créez votre compte';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get loginAction => 'SE CONNECTER';

  @override
  String get registerAction => 'S’INSCRIRE';

  @override
  String get switchToRegister => 'Pas encore de compte ? Inscrivez-vous';

  @override
  String get switchToLogin => 'Vous avez déjà un compte ? Connectez-vous';

  @override
  String get emailRequiredError => 'Saisissez une adresse e-mail.';

  @override
  String get emailInvalidError => 'Saisissez une adresse e-mail valide.';

  @override
  String get passwordRequiredError => 'Saisissez le mot de passe.';

  @override
  String get passwordLengthError =>
      'Le mot de passe doit contenir au moins 6 caractères.';

  @override
  String get invalidEmailError => 'L’adresse e-mail n’est pas valide.';

  @override
  String get invalidCredentialsError => 'E-mail ou mot de passe incorrect.';

  @override
  String get emailAlreadyInUseError => 'Un compte existe déjà avec cet e-mail.';

  @override
  String get weakPasswordError => 'Le mot de passe choisi est trop faible.';

  @override
  String get networkError => 'Vérifiez votre connexion Internet.';

  @override
  String get tooManyRequestsError =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get operationNotAllowedError =>
      'Cette méthode de connexion n’est pas activée.';

  @override
  String get authGenericError => 'L’opération n’a pas pu être effectuée.';

  @override
  String get databaseUpdateError =>
      'La base de données n’a pas pu être mise à jour.';

  @override
  String get unexpectedError => 'Une erreur inattendue s’est produite.';

  @override
  String get nearbyEventsEmpty =>
      'Aucun événement à proximité.\nSoyez le premier à en créer un !';

  @override
  String get eventsLoadingError => 'Erreur lors du chargement des événements.';

  @override
  String missingPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il manque $count joueurs',
      one: 'Il manque 1 joueur',
      zero: 'Aucun joueur manquant',
    );
    return '$_temp0';
  }

  @override
  String get changeProfilePhoto => 'Changer la photo de profil';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir dans la galerie';

  @override
  String get photoUpdated => 'Photo mise à jour !';

  @override
  String get photoUploadError => 'Erreur lors de l’envoi de la photo.';

  @override
  String get editUsername => 'Modifier le nom d’utilisateur';

  @override
  String get usernameHint => 'Choisissez votre nom...';

  @override
  String get editBio => 'Modifier la biographie';

  @override
  String get bioHint => 'Parlez-nous de vous...';

  @override
  String get noPublishedEvents => 'Vous n’avez encore publié aucun événement.';

  @override
  String get noJoinedEvents => 'Vous ne participez encore à aucun événement.';

  @override
  String get userNotFound => 'Utilisateur introuvable';

  @override
  String get profileLoadingError => 'Erreur lors du chargement du profil.';

  @override
  String get profileUnavailable => 'Profil indisponible.';

  @override
  String get defaultProfileBio => 'Passionné de sport !';

  @override
  String get tapToEdit => 'Touchez pour modifier';

  @override
  String get myAnnouncements => 'MES ÉVÉNEMENTS';

  @override
  String get myParticipations => 'MES PARTICIPATIONS';

  @override
  String get logoutAction => 'SE DÉCONNECTER';

  @override
  String get editUsernameTooltip => 'Modifier le nom d’utilisateur';

  @override
  String get editBioTooltip => 'Modifier la biographie';

  @override
  String get changePhotoTooltip => 'Changer la photo de profil';

  @override
  String get newEvent => 'Nouvel événement';

  @override
  String get eventTitleLabel => 'Titre';

  @override
  String get eventPlaceLabel => 'Lieu (ex. stade)';

  @override
  String get eventDateTimeLabel => 'Date et heure';

  @override
  String get eventDescriptionLabel => 'Description';

  @override
  String get missingPlayersLabel => 'Joueurs recherchés';

  @override
  String get contactLabel => 'Contact (IG / WA)';

  @override
  String get categoryLabel => 'Catégorie';

  @override
  String get levelLabel => 'Niveau';

  @override
  String get publishNow => 'Publier maintenant';

  @override
  String get requiredEventFields =>
      'Saisissez un titre, un lieu, une date, un contact et le nombre de joueurs recherchés.';

  @override
  String get addressNotFound =>
      'Adresse introuvable ; une position approximative a été utilisée.';

  @override
  String get eventPublished => 'Événement publié !';

  @override
  String get eventCreationError => 'L’événement n’a pas pu être publié.';

  @override
  String get eventDateMustBeFuture => 'Choisis une date et une heure futures.';

  @override
  String get eventExpired => 'Cet événement est déjà terminé.';

  @override
  String get signInToJoin => 'CONNECTEZ-VOUS POUR PARTICIPER';

  @override
  String get joinEventButton => 'PARTICIPER';

  @override
  String get leaveEventButton => 'ANNULER LA PARTICIPATION';

  @override
  String get eventFullButton => 'ÉVÉNEMENT COMPLET';

  @override
  String get eventJoined => 'Participation confirmée !';

  @override
  String get eventLeft => 'Participation annulée.';

  @override
  String get eventAlreadyJoined => 'Vous participez déjà à cet événement.';

  @override
  String get eventNotJoined => 'Vous ne figurez pas parmi les participants.';

  @override
  String get eventFull => 'Il ne reste plus de places.';

  @override
  String get eventUnavailable => 'Cet événement n’est plus disponible.';

  @override
  String get creatorCannotJoin =>
      'Vous êtes déjà l’organisateur de cet événement.';

  @override
  String get participationError =>
      'La participation n’a pas pu être mise à jour.';

  @override
  String distanceMeters(int distance) {
    return ' (à $distance m de vous)';
  }

  @override
  String distanceKilometers(String distance) {
    return ' (à $distance km de vous)';
  }

  @override
  String get descriptionLabel => 'Description :';

  @override
  String get noDescription => 'Aucune description.';

  @override
  String get deleteAnnouncement => 'Supprimer l’événement';

  @override
  String get deleteEventConfirmation =>
      'Voulez-vous vraiment supprimer cet événement ?';

  @override
  String get eventDeleted => 'Événement supprimé';

  @override
  String get deleteEventButton => 'SUPPRIMER L’ÉVÉNEMENT';

  @override
  String get contactOrganizer => 'Contacter l’organisateur';

  @override
  String writeToContact(String contact) {
    return 'Écrivez à :\n\n$contact';
  }

  @override
  String get showContactButton => 'AFFICHER LE CONTACT';

  @override
  String get shareEventTooltip => 'Partager l’événement';

  @override
  String shareEventMessage(
    String title,
    String place,
    String date,
    String players,
  ) {
    return '🔥 Une partie est organisée sur PlayZone !\n\n🏆 $title\n📍 Où : $place\n🕒 Quand : $date\n👥 $players\n\nOuvrez PlayZone pour participer ou contactez l’organisateur !';
  }
}
