import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'PlayZone'**
  String get appTitle;

  /// No description provided for @languageTooltip.
  ///
  /// In it, this message translates to:
  /// **'Cambia lingua'**
  String get languageTooltip;

  /// No description provided for @languageItalian.
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// No description provided for @languageEnglish.
  ///
  /// In it, this message translates to:
  /// **'Inglese'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In it, this message translates to:
  /// **'Spagnolo'**
  String get languageSpanish;

  /// No description provided for @languageFrench.
  ///
  /// In it, this message translates to:
  /// **'Francese'**
  String get languageFrench;

  /// No description provided for @languageGerman.
  ///
  /// In it, this message translates to:
  /// **'Tedesco'**
  String get languageGerman;

  /// No description provided for @createEvent.
  ///
  /// In it, this message translates to:
  /// **'CREA'**
  String get createEvent;

  /// No description provided for @mapTab.
  ///
  /// In it, this message translates to:
  /// **'Mappa'**
  String get mapTab;

  /// No description provided for @eventsTab.
  ///
  /// In it, this message translates to:
  /// **'Eventi'**
  String get eventsTab;

  /// No description provided for @profileTab.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get profileTab;

  /// No description provided for @cancelAction.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancelAction;

  /// No description provided for @saveAction.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get saveAction;

  /// No description provided for @closeAction.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get closeAction;

  /// No description provided for @deleteAction.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get deleteAction;

  /// No description provided for @sportAll.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get sportAll;

  /// No description provided for @sportFootball.
  ///
  /// In it, this message translates to:
  /// **'Calcio'**
  String get sportFootball;

  /// No description provided for @sportTennis.
  ///
  /// In it, this message translates to:
  /// **'Tennis'**
  String get sportTennis;

  /// No description provided for @sportPadel.
  ///
  /// In it, this message translates to:
  /// **'Padel'**
  String get sportPadel;

  /// No description provided for @sportBasketball.
  ///
  /// In it, this message translates to:
  /// **'Basket'**
  String get sportBasketball;

  /// No description provided for @sportVolleyball.
  ///
  /// In it, this message translates to:
  /// **'Pallavolo'**
  String get sportVolleyball;

  /// No description provided for @sportVideoGames.
  ///
  /// In it, this message translates to:
  /// **'Videogiochi'**
  String get sportVideoGames;

  /// No description provided for @sportOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get sportOther;

  /// No description provided for @levelBeginner.
  ///
  /// In it, this message translates to:
  /// **'Principiante'**
  String get levelBeginner;

  /// No description provided for @levelAmateur.
  ///
  /// In it, this message translates to:
  /// **'Amatoriale'**
  String get levelAmateur;

  /// No description provided for @levelCompetitive.
  ///
  /// In it, this message translates to:
  /// **'Competitivo'**
  String get levelCompetitive;

  /// No description provided for @eventLevelValue.
  ///
  /// In it, this message translates to:
  /// **'Livello: {level}'**
  String eventLevelValue(String level);

  /// No description provided for @authLoginSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Accedi per giocare'**
  String get authLoginSubtitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Crea il tuo account'**
  String get authRegisterSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In it, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In it, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In it, this message translates to:
  /// **'Mostra password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In it, this message translates to:
  /// **'Nascondi password'**
  String get hidePassword;

  /// No description provided for @loginAction.
  ///
  /// In it, this message translates to:
  /// **'ACCEDI'**
  String get loginAction;

  /// No description provided for @registerAction.
  ///
  /// In it, this message translates to:
  /// **'REGISTRATI'**
  String get registerAction;

  /// No description provided for @switchToRegister.
  ///
  /// In it, this message translates to:
  /// **'Non hai un account? Registrati'**
  String get switchToRegister;

  /// No description provided for @switchToLogin.
  ///
  /// In it, this message translates to:
  /// **'Hai già un account? Accedi'**
  String get switchToLogin;

  /// No description provided for @emailRequiredError.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un indirizzo email.'**
  String get emailRequiredError;

  /// No description provided for @emailInvalidError.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un indirizzo email valido.'**
  String get emailInvalidError;

  /// No description provided for @passwordRequiredError.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la password.'**
  String get passwordRequiredError;

  /// No description provided for @passwordLengthError.
  ///
  /// In it, this message translates to:
  /// **'La password deve contenere almeno 6 caratteri.'**
  String get passwordLengthError;

  /// No description provided for @invalidEmailError.
  ///
  /// In it, this message translates to:
  /// **'L’indirizzo email non è valido.'**
  String get invalidEmailError;

  /// No description provided for @invalidCredentialsError.
  ///
  /// In it, this message translates to:
  /// **'Email o password non corrette.'**
  String get invalidCredentialsError;

  /// No description provided for @emailAlreadyInUseError.
  ///
  /// In it, this message translates to:
  /// **'Esiste già un account con questa email.'**
  String get emailAlreadyInUseError;

  /// No description provided for @weakPasswordError.
  ///
  /// In it, this message translates to:
  /// **'La password scelta è troppo debole.'**
  String get weakPasswordError;

  /// No description provided for @networkError.
  ///
  /// In it, this message translates to:
  /// **'Controlla la connessione a Internet.'**
  String get networkError;

  /// No description provided for @tooManyRequestsError.
  ///
  /// In it, this message translates to:
  /// **'Troppi tentativi. Riprova tra qualche minuto.'**
  String get tooManyRequestsError;

  /// No description provided for @operationNotAllowedError.
  ///
  /// In it, this message translates to:
  /// **'Questo metodo di accesso non è abilitato.'**
  String get operationNotAllowedError;

  /// No description provided for @authGenericError.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile completare l’operazione.'**
  String get authGenericError;

  /// No description provided for @databaseUpdateError.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile aggiornare il database.'**
  String get databaseUpdateError;

  /// No description provided for @unexpectedError.
  ///
  /// In it, this message translates to:
  /// **'Si è verificato un errore imprevisto.'**
  String get unexpectedError;

  /// No description provided for @nearbyEventsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun evento nelle vicinanze.\nSii il primo a crearne uno!'**
  String get nearbyEventsEmpty;

  /// No description provided for @eventsLoadingError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il caricamento degli eventi.'**
  String get eventsLoadingError;

  /// No description provided for @missingPlayers.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessun giocatore mancante} =1{Manca 1 giocatore} other{Mancano {count} giocatori}}'**
  String missingPlayers(int count);

  /// No description provided for @changeProfilePhoto.
  ///
  /// In it, this message translates to:
  /// **'Cambia foto profilo'**
  String get changeProfilePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In it, this message translates to:
  /// **'Scatta una foto'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In it, this message translates to:
  /// **'Scegli dalla galleria'**
  String get chooseFromGallery;

  /// No description provided for @photoUpdated.
  ///
  /// In it, this message translates to:
  /// **'Foto aggiornata!'**
  String get photoUpdated;

  /// No description provided for @photoUploadError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il caricamento della foto.'**
  String get photoUploadError;

  /// No description provided for @editUsername.
  ///
  /// In it, this message translates to:
  /// **'Modifica username'**
  String get editUsername;

  /// No description provided for @usernameHint.
  ///
  /// In it, this message translates to:
  /// **'Scegli il tuo nome...'**
  String get usernameHint;

  /// No description provided for @editBio.
  ///
  /// In it, this message translates to:
  /// **'Modifica bio'**
  String get editBio;

  /// No description provided for @bioHint.
  ///
  /// In it, this message translates to:
  /// **'Racconta qualcosa di te...'**
  String get bioHint;

  /// No description provided for @noPublishedEvents.
  ///
  /// In it, this message translates to:
  /// **'Non hai ancora pubblicato nessun evento.'**
  String get noPublishedEvents;

  /// No description provided for @noJoinedEvents.
  ///
  /// In it, this message translates to:
  /// **'Non stai partecipando a nessun evento.'**
  String get noJoinedEvents;

  /// No description provided for @userNotFound.
  ///
  /// In it, this message translates to:
  /// **'Utente non trovato'**
  String get userNotFound;

  /// No description provided for @profileLoadingError.
  ///
  /// In it, this message translates to:
  /// **'Errore durante il caricamento del profilo.'**
  String get profileLoadingError;

  /// No description provided for @profileUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Profilo non disponibile.'**
  String get profileUnavailable;

  /// No description provided for @defaultProfileBio.
  ///
  /// In it, this message translates to:
  /// **'Appassionato di sport!'**
  String get defaultProfileBio;

  /// No description provided for @tapToEdit.
  ///
  /// In it, this message translates to:
  /// **'Tocca per modificare'**
  String get tapToEdit;

  /// No description provided for @myAnnouncements.
  ///
  /// In it, this message translates to:
  /// **'I MIEI ANNUNCI'**
  String get myAnnouncements;

  /// No description provided for @myParticipations.
  ///
  /// In it, this message translates to:
  /// **'LE MIE PARTECIPAZIONI'**
  String get myParticipations;

  /// No description provided for @logoutAction.
  ///
  /// In it, this message translates to:
  /// **'ESCI DALL’ACCOUNT'**
  String get logoutAction;

  /// No description provided for @editUsernameTooltip.
  ///
  /// In it, this message translates to:
  /// **'Modifica username'**
  String get editUsernameTooltip;

  /// No description provided for @editBioTooltip.
  ///
  /// In it, this message translates to:
  /// **'Modifica biografia'**
  String get editBioTooltip;

  /// No description provided for @changePhotoTooltip.
  ///
  /// In it, this message translates to:
  /// **'Cambia foto profilo'**
  String get changePhotoTooltip;

  /// No description provided for @newEvent.
  ///
  /// In it, this message translates to:
  /// **'Nuovo annuncio'**
  String get newEvent;

  /// No description provided for @eventTitleLabel.
  ///
  /// In it, this message translates to:
  /// **'Titolo'**
  String get eventTitleLabel;

  /// No description provided for @eventPlaceLabel.
  ///
  /// In it, this message translates to:
  /// **'Luogo (es. Stadio)'**
  String get eventPlaceLabel;

  /// No description provided for @eventDateTimeLabel.
  ///
  /// In it, this message translates to:
  /// **'Data e ora'**
  String get eventDateTimeLabel;

  /// No description provided for @eventDescriptionLabel.
  ///
  /// In it, this message translates to:
  /// **'Descrizione'**
  String get eventDescriptionLabel;

  /// No description provided for @missingPlayersLabel.
  ///
  /// In it, this message translates to:
  /// **'Mancanti'**
  String get missingPlayersLabel;

  /// No description provided for @contactLabel.
  ///
  /// In it, this message translates to:
  /// **'Contatto (IG / WA)'**
  String get contactLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get categoryLabel;

  /// No description provided for @levelLabel.
  ///
  /// In it, this message translates to:
  /// **'Livello'**
  String get levelLabel;

  /// No description provided for @publishNow.
  ///
  /// In it, this message translates to:
  /// **'Pubblica ora'**
  String get publishNow;

  /// No description provided for @requiredEventFields.
  ///
  /// In it, this message translates to:
  /// **'Compila titolo, luogo, data, contatto e giocatori mancanti.'**
  String get requiredEventFields;

  /// No description provided for @addressNotFound.
  ///
  /// In it, this message translates to:
  /// **'Indirizzo non trovato, usata una posizione approssimativa.'**
  String get addressNotFound;

  /// No description provided for @eventPublished.
  ///
  /// In it, this message translates to:
  /// **'Annuncio pubblicato!'**
  String get eventPublished;

  /// No description provided for @eventCreationError.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile pubblicare l’annuncio.'**
  String get eventCreationError;

  /// No description provided for @eventDateMustBeFuture.
  ///
  /// In it, this message translates to:
  /// **'Scegli una data e un orario futuri.'**
  String get eventDateMustBeFuture;

  /// No description provided for @eventExpired.
  ///
  /// In it, this message translates to:
  /// **'Questo evento è già terminato.'**
  String get eventExpired;

  /// No description provided for @signInToJoin.
  ///
  /// In it, this message translates to:
  /// **'ACCEDI PER PARTECIPARE'**
  String get signInToJoin;

  /// No description provided for @joinEventButton.
  ///
  /// In it, this message translates to:
  /// **'PARTECIPA'**
  String get joinEventButton;

  /// No description provided for @leaveEventButton.
  ///
  /// In it, this message translates to:
  /// **'ANNULLA PARTECIPAZIONE'**
  String get leaveEventButton;

  /// No description provided for @eventFullButton.
  ///
  /// In it, this message translates to:
  /// **'EVENTO AL COMPLETO'**
  String get eventFullButton;

  /// No description provided for @eventJoined.
  ///
  /// In it, this message translates to:
  /// **'Partecipazione confermata!'**
  String get eventJoined;

  /// No description provided for @eventLeft.
  ///
  /// In it, this message translates to:
  /// **'Partecipazione annullata.'**
  String get eventLeft;

  /// No description provided for @eventAlreadyJoined.
  ///
  /// In it, this message translates to:
  /// **'Stai già partecipando a questo evento.'**
  String get eventAlreadyJoined;

  /// No description provided for @eventNotJoined.
  ///
  /// In it, this message translates to:
  /// **'Non risulti tra i partecipanti.'**
  String get eventNotJoined;

  /// No description provided for @eventFull.
  ///
  /// In it, this message translates to:
  /// **'Non ci sono più posti disponibili.'**
  String get eventFull;

  /// No description provided for @eventUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Questo evento non è più disponibile.'**
  String get eventUnavailable;

  /// No description provided for @creatorCannotJoin.
  ///
  /// In it, this message translates to:
  /// **'Sei già l’organizzatore di questo evento.'**
  String get creatorCannotJoin;

  /// No description provided for @participationError.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile aggiornare la partecipazione.'**
  String get participationError;

  /// No description provided for @distanceMeters.
  ///
  /// In it, this message translates to:
  /// **' ({distance} m da te)'**
  String distanceMeters(int distance);

  /// No description provided for @distanceKilometers.
  ///
  /// In it, this message translates to:
  /// **' ({distance} km da te)'**
  String distanceKilometers(String distance);

  /// No description provided for @descriptionLabel.
  ///
  /// In it, this message translates to:
  /// **'Descrizione:'**
  String get descriptionLabel;

  /// No description provided for @noDescription.
  ///
  /// In it, this message translates to:
  /// **'Nessuna descrizione.'**
  String get noDescription;

  /// No description provided for @deleteAnnouncement.
  ///
  /// In it, this message translates to:
  /// **'Elimina annuncio'**
  String get deleteAnnouncement;

  /// No description provided for @deleteEventConfirmation.
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare questo evento?'**
  String get deleteEventConfirmation;

  /// No description provided for @eventDeleted.
  ///
  /// In it, this message translates to:
  /// **'Evento eliminato'**
  String get eventDeleted;

  /// No description provided for @deleteEventButton.
  ///
  /// In it, this message translates to:
  /// **'ELIMINA EVENTO'**
  String get deleteEventButton;

  /// No description provided for @contactOrganizer.
  ///
  /// In it, this message translates to:
  /// **'Contatta l’organizzatore'**
  String get contactOrganizer;

  /// No description provided for @writeToContact.
  ///
  /// In it, this message translates to:
  /// **'Scrivi a:\n\n{contact}'**
  String writeToContact(String contact);

  /// No description provided for @showContactButton.
  ///
  /// In it, this message translates to:
  /// **'MOSTRA CONTATTO'**
  String get showContactButton;

  /// No description provided for @shareEventTooltip.
  ///
  /// In it, this message translates to:
  /// **'Condividi evento'**
  String get shareEventTooltip;

  /// No description provided for @shareEventMessage.
  ///
  /// In it, this message translates to:
  /// **'🔥 Ehi! C’è una partita su PlayZone:\n\n🏆 {title}\n📍 Dove: {place}\n🕒 Quando: {date}\n👥 {players}\n\nApri PlayZone per unirti o contatta l’organizzatore!'**
  String shareEventMessage(
    String title,
    String place,
    String date,
    String players,
  );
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
      <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
