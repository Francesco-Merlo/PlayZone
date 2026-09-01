// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'PlayZone';

  @override
  String get languageTooltip => 'Cambia lingua';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'Inglese';

  @override
  String get languageSpanish => 'Spagnolo';

  @override
  String get languageFrench => 'Francese';

  @override
  String get languageGerman => 'Tedesco';

  @override
  String get createEvent => 'CREA';

  @override
  String get mapTab => 'Mappa';

  @override
  String get eventsTab => 'Eventi';

  @override
  String get profileTab => 'Profilo';

  @override
  String get cancelAction => 'Annulla';

  @override
  String get saveAction => 'Salva';

  @override
  String get closeAction => 'Chiudi';

  @override
  String get deleteAction => 'Elimina';

  @override
  String get sportAll => 'Tutti';

  @override
  String get sportFootball => 'Calcio';

  @override
  String get sportTennis => 'Tennis';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportBasketball => 'Basket';

  @override
  String get sportVolleyball => 'Pallavolo';

  @override
  String get sportVideoGames => 'Videogiochi';

  @override
  String get sportOther => 'Altro';

  @override
  String get levelBeginner => 'Principiante';

  @override
  String get levelAmateur => 'Amatoriale';

  @override
  String get levelCompetitive => 'Competitivo';

  @override
  String eventLevelValue(String level) {
    return 'Livello: $level';
  }

  @override
  String get authLoginSubtitle => 'Accedi per giocare';

  @override
  String get authRegisterSubtitle => 'Crea il tuo account';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Mostra password';

  @override
  String get hidePassword => 'Nascondi password';

  @override
  String get loginAction => 'ACCEDI';

  @override
  String get registerAction => 'REGISTRATI';

  @override
  String get switchToRegister => 'Non hai un account? Registrati';

  @override
  String get switchToLogin => 'Hai già un account? Accedi';

  @override
  String get emailRequiredError => 'Inserisci un indirizzo email.';

  @override
  String get emailInvalidError => 'Inserisci un indirizzo email valido.';

  @override
  String get passwordRequiredError => 'Inserisci la password.';

  @override
  String get passwordLengthError =>
      'La password deve contenere almeno 6 caratteri.';

  @override
  String get invalidEmailError => 'L’indirizzo email non è valido.';

  @override
  String get invalidCredentialsError => 'Email o password non corrette.';

  @override
  String get emailAlreadyInUseError =>
      'Esiste già un account con questa email.';

  @override
  String get weakPasswordError => 'La password scelta è troppo debole.';

  @override
  String get networkError => 'Controlla la connessione a Internet.';

  @override
  String get tooManyRequestsError =>
      'Troppi tentativi. Riprova tra qualche minuto.';

  @override
  String get operationNotAllowedError =>
      'Questo metodo di accesso non è abilitato.';

  @override
  String get authGenericError =>
      'Non è stato possibile completare l’operazione.';

  @override
  String get databaseUpdateError =>
      'Non è stato possibile aggiornare il database.';

  @override
  String get unexpectedError => 'Si è verificato un errore imprevisto.';

  @override
  String get nearbyEventsEmpty =>
      'Nessun evento nelle vicinanze.\nSii il primo a crearne uno!';

  @override
  String get eventsLoadingError =>
      'Errore durante il caricamento degli eventi.';

  @override
  String missingPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count giocatori',
      one: 'Manca 1 giocatore',
      zero: 'Nessun giocatore mancante',
    );
    return '$_temp0';
  }

  @override
  String get changeProfilePhoto => 'Cambia foto profilo';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get chooseFromGallery => 'Scegli dalla galleria';

  @override
  String get photoUpdated => 'Foto aggiornata!';

  @override
  String get photoUploadError => 'Errore durante il caricamento della foto.';

  @override
  String get editUsername => 'Modifica username';

  @override
  String get usernameHint => 'Scegli il tuo nome...';

  @override
  String get editBio => 'Modifica bio';

  @override
  String get bioHint => 'Racconta qualcosa di te...';

  @override
  String get noPublishedEvents => 'Non hai ancora pubblicato nessun evento.';

  @override
  String get noJoinedEvents => 'Non stai partecipando a nessun evento.';

  @override
  String get userNotFound => 'Utente non trovato';

  @override
  String get profileLoadingError =>
      'Errore durante il caricamento del profilo.';

  @override
  String get profileUnavailable => 'Profilo non disponibile.';

  @override
  String get defaultProfileBio => 'Appassionato di sport!';

  @override
  String get tapToEdit => 'Tocca per modificare';

  @override
  String get myAnnouncements => 'I MIEI ANNUNCI';

  @override
  String get myParticipations => 'LE MIE PARTECIPAZIONI';

  @override
  String get logoutAction => 'ESCI DALL’ACCOUNT';

  @override
  String get editUsernameTooltip => 'Modifica username';

  @override
  String get editBioTooltip => 'Modifica biografia';

  @override
  String get changePhotoTooltip => 'Cambia foto profilo';

  @override
  String get newEvent => 'Nuovo annuncio';

  @override
  String get eventTitleLabel => 'Titolo';

  @override
  String get eventPlaceLabel => 'Luogo (es. Stadio)';

  @override
  String get eventDateTimeLabel => 'Data e ora';

  @override
  String get eventDescriptionLabel => 'Descrizione';

  @override
  String get missingPlayersLabel => 'Mancanti';

  @override
  String get contactLabel => 'Contatto (IG / WA)';

  @override
  String get categoryLabel => 'Categoria';

  @override
  String get levelLabel => 'Livello';

  @override
  String get publishNow => 'Pubblica ora';

  @override
  String get requiredEventFields =>
      'Compila titolo, luogo, data, contatto e giocatori mancanti.';

  @override
  String get addressNotFound =>
      'Indirizzo non trovato, usata una posizione approssimativa.';

  @override
  String get eventPublished => 'Annuncio pubblicato!';

  @override
  String get eventCreationError =>
      'Non è stato possibile pubblicare l’annuncio.';

  @override
  String get eventDateMustBeFuture => 'Scegli una data e un orario futuri.';

  @override
  String get eventExpired => 'Questo evento è già terminato.';

  @override
  String get signInToJoin => 'ACCEDI PER PARTECIPARE';

  @override
  String get joinEventButton => 'PARTECIPA';

  @override
  String get leaveEventButton => 'ANNULLA PARTECIPAZIONE';

  @override
  String get eventFullButton => 'EVENTO AL COMPLETO';

  @override
  String get eventJoined => 'Partecipazione confermata!';

  @override
  String get eventLeft => 'Partecipazione annullata.';

  @override
  String get eventAlreadyJoined => 'Stai già partecipando a questo evento.';

  @override
  String get eventNotJoined => 'Non risulti tra i partecipanti.';

  @override
  String get eventFull => 'Non ci sono più posti disponibili.';

  @override
  String get eventUnavailable => 'Questo evento non è più disponibile.';

  @override
  String get creatorCannotJoin => 'Sei già l’organizzatore di questo evento.';

  @override
  String get participationError =>
      'Non è stato possibile aggiornare la partecipazione.';

  @override
  String distanceMeters(int distance) {
    return ' ($distance m da te)';
  }

  @override
  String distanceKilometers(String distance) {
    return ' ($distance km da te)';
  }

  @override
  String get descriptionLabel => 'Descrizione:';

  @override
  String get noDescription => 'Nessuna descrizione.';

  @override
  String get deleteAnnouncement => 'Elimina annuncio';

  @override
  String get deleteEventConfirmation =>
      'Sei sicuro di voler eliminare questo evento?';

  @override
  String get eventDeleted => 'Evento eliminato';

  @override
  String get deleteEventButton => 'ELIMINA EVENTO';

  @override
  String get contactOrganizer => 'Contatta l’organizzatore';

  @override
  String writeToContact(String contact) {
    return 'Scrivi a:\n\n$contact';
  }

  @override
  String get showContactButton => 'MOSTRA CONTATTO';

  @override
  String get shareEventTooltip => 'Condividi evento';

  @override
  String shareEventMessage(
    String title,
    String place,
    String date,
    String players,
  ) {
    return '🔥 Ehi! C’è una partita su PlayZone:\n\n🏆 $title\n📍 Dove: $place\n🕒 Quando: $date\n👥 $players\n\nApri PlayZone per unirti o contatta l’organizzatore!';
  }
}
