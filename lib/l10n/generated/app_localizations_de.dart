// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'PlayZone';

  @override
  String get languageTooltip => 'Sprache ändern';

  @override
  String get languageItalian => 'Italienisch';

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get languageSpanish => 'Spanisch';

  @override
  String get languageFrench => 'Französisch';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get createEvent => 'ERSTELLEN';

  @override
  String get mapTab => 'Karte';

  @override
  String get eventsTab => 'Events';

  @override
  String get profileTab => 'Profil';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get saveAction => 'Speichern';

  @override
  String get closeAction => 'Schließen';

  @override
  String get deleteAction => 'Löschen';

  @override
  String get sportAll => 'Alle';

  @override
  String get sportFootball => 'Fußball';

  @override
  String get sportTennis => 'Tennis';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportBasketball => 'Basketball';

  @override
  String get sportVolleyball => 'Volleyball';

  @override
  String get sportVideoGames => 'Videospiele';

  @override
  String get sportOther => 'Andere';

  @override
  String get levelBeginner => 'Anfänger';

  @override
  String get levelAmateur => 'Amateur';

  @override
  String get levelCompetitive => 'Wettkampf';

  @override
  String eventLevelValue(String level) {
    return 'Niveau: $level';
  }

  @override
  String get authLoginSubtitle => 'Melde dich an, um mitzuspielen';

  @override
  String get authRegisterSubtitle => 'Erstelle dein Konto';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort ausblenden';

  @override
  String get loginAction => 'ANMELDEN';

  @override
  String get registerAction => 'REGISTRIEREN';

  @override
  String get switchToRegister => 'Noch kein Konto? Registrieren';

  @override
  String get switchToLogin => 'Du hast bereits ein Konto? Anmelden';

  @override
  String get emailRequiredError => 'Gib eine E-Mail-Adresse ein.';

  @override
  String get emailInvalidError => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get passwordRequiredError => 'Gib dein Passwort ein.';

  @override
  String get passwordLengthError =>
      'Das Passwort muss mindestens 6 Zeichen enthalten.';

  @override
  String get invalidEmailError => 'Die E-Mail-Adresse ist ungültig.';

  @override
  String get invalidCredentialsError => 'E-Mail oder Passwort ist falsch.';

  @override
  String get emailAlreadyInUseError =>
      'Für diese E-Mail existiert bereits ein Konto.';

  @override
  String get weakPasswordError => 'Das gewählte Passwort ist zu schwach.';

  @override
  String get networkError => 'Überprüfe deine Internetverbindung.';

  @override
  String get tooManyRequestsError =>
      'Zu viele Versuche. Probiere es in einigen Minuten erneut.';

  @override
  String get operationNotAllowedError =>
      'Diese Anmeldemethode ist nicht aktiviert.';

  @override
  String get authGenericError =>
      'Der Vorgang konnte nicht abgeschlossen werden.';

  @override
  String get databaseUpdateError =>
      'Die Datenbank konnte nicht aktualisiert werden.';

  @override
  String get unexpectedError => 'Ein unerwarteter Fehler ist aufgetreten.';

  @override
  String get nearbyEventsEmpty =>
      'Keine Events in der Nähe.\nErstelle das erste!';

  @override
  String get eventsLoadingError => 'Fehler beim Laden der Events.';

  @override
  String missingPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spieler fehlen',
      one: '1 Spieler fehlt',
      zero: 'Keine weiteren Spieler benötigt',
    );
    return '$_temp0';
  }

  @override
  String get changeProfilePhoto => 'Profilbild ändern';

  @override
  String get takePhoto => 'Foto aufnehmen';

  @override
  String get chooseFromGallery => 'Aus der Galerie auswählen';

  @override
  String get photoUpdated => 'Foto aktualisiert!';

  @override
  String get photoUploadError => 'Fehler beim Hochladen des Fotos.';

  @override
  String get editUsername => 'Benutzernamen bearbeiten';

  @override
  String get usernameHint => 'Wähle deinen Namen...';

  @override
  String get editBio => 'Biografie bearbeiten';

  @override
  String get bioHint => 'Erzähle etwas über dich...';

  @override
  String get noPublishedEvents => 'Du hast noch keine Events veröffentlicht.';

  @override
  String get noJoinedEvents => 'Du nimmst noch an keinem Event teil.';

  @override
  String get userNotFound => 'Benutzer nicht gefunden';

  @override
  String get profileLoadingError => 'Fehler beim Laden des Profils.';

  @override
  String get profileUnavailable => 'Profil nicht verfügbar.';

  @override
  String get defaultProfileBio => 'Sportbegeistert!';

  @override
  String get tapToEdit => 'Zum Bearbeiten tippen';

  @override
  String get myAnnouncements => 'MEINE EVENTS';

  @override
  String get myParticipations => 'MEINE TEILNAHMEN';

  @override
  String get logoutAction => 'ABMELDEN';

  @override
  String get editUsernameTooltip => 'Benutzernamen bearbeiten';

  @override
  String get editBioTooltip => 'Biografie bearbeiten';

  @override
  String get changePhotoTooltip => 'Profilbild ändern';

  @override
  String get newEvent => 'Neues Event';

  @override
  String get eventTitleLabel => 'Titel';

  @override
  String get eventPlaceLabel => 'Ort (z. B. Stadion)';

  @override
  String get eventDateTimeLabel => 'Datum und Uhrzeit';

  @override
  String get eventDescriptionLabel => 'Beschreibung';

  @override
  String get missingPlayersLabel => 'Gesuchte Spieler';

  @override
  String get contactLabel => 'Kontakt (IG / WA)';

  @override
  String get categoryLabel => 'Kategorie';

  @override
  String get levelLabel => 'Niveau';

  @override
  String get publishNow => 'Jetzt veröffentlichen';

  @override
  String get requiredEventFields =>
      'Gib Titel, Ort, Datum, Kontakt und Anzahl der gesuchten Spieler ein.';

  @override
  String get addressNotFound =>
      'Adresse nicht gefunden; eine ungefähre Position wurde verwendet.';

  @override
  String get eventPublished => 'Event veröffentlicht!';

  @override
  String get eventCreationError =>
      'Das Event konnte nicht veröffentlicht werden.';

  @override
  String get eventDateMustBeFuture =>
      'Wähle ein zukünftiges Datum und eine zukünftige Uhrzeit.';

  @override
  String get eventExpired => 'Dieses Event ist bereits beendet.';

  @override
  String get signInToJoin => 'ZUM TEILNEHMEN ANMELDEN';

  @override
  String get joinEventButton => 'TEILNEHMEN';

  @override
  String get leaveEventButton => 'TEILNAHME ABSAGEN';

  @override
  String get eventFullButton => 'EVENT AUSGEBUCHT';

  @override
  String get eventJoined => 'Teilnahme bestätigt!';

  @override
  String get eventLeft => 'Teilnahme abgesagt.';

  @override
  String get eventAlreadyJoined => 'Du nimmst bereits an diesem Event teil.';

  @override
  String get eventNotJoined => 'Du bist nicht als Teilnehmer eingetragen.';

  @override
  String get eventFull => 'Es sind keine Plätze mehr frei.';

  @override
  String get eventUnavailable => 'Dieses Event ist nicht mehr verfügbar.';

  @override
  String get creatorCannotJoin =>
      'Du bist bereits der Veranstalter dieses Events.';

  @override
  String get participationError =>
      'Die Teilnahme konnte nicht aktualisiert werden.';

  @override
  String distanceMeters(int distance) {
    return ' ($distance m entfernt)';
  }

  @override
  String distanceKilometers(String distance) {
    return ' ($distance km entfernt)';
  }

  @override
  String get descriptionLabel => 'Beschreibung:';

  @override
  String get noDescription => 'Keine Beschreibung.';

  @override
  String get deleteAnnouncement => 'Event löschen';

  @override
  String get deleteEventConfirmation =>
      'Möchtest du dieses Event wirklich löschen?';

  @override
  String get eventDeleted => 'Event gelöscht';

  @override
  String get deleteEventButton => 'EVENT LÖSCHEN';

  @override
  String get contactOrganizer => 'Veranstalter kontaktieren';

  @override
  String writeToContact(String contact) {
    return 'Schreibe an:\n\n$contact';
  }

  @override
  String get showContactButton => 'KONTAKT ANZEIGEN';

  @override
  String get shareEventTooltip => 'Event teilen';

  @override
  String shareEventMessage(
    String title,
    String place,
    String date,
    String players,
  ) {
    return '🔥 Auf PlayZone findet ein Spiel statt!\n\n🏆 $title\n📍 Wo: $place\n🕒 Wann: $date\n👥 $players\n\nÖffne PlayZone, um teilzunehmen, oder kontaktiere den Veranstalter!';
  }
}
