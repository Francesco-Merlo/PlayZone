// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PlayZone';

  @override
  String get languageTooltip => 'Change language';

  @override
  String get languageItalian => 'Italian';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageFrench => 'French';

  @override
  String get languageGerman => 'German';

  @override
  String get createEvent => 'CREATE';

  @override
  String get mapTab => 'Map';

  @override
  String get eventsTab => 'Events';

  @override
  String get profileTab => 'Profile';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get saveAction => 'Save';

  @override
  String get closeAction => 'Close';

  @override
  String get deleteAction => 'Delete';

  @override
  String get sportAll => 'All';

  @override
  String get sportFootball => 'Football';

  @override
  String get sportTennis => 'Tennis';

  @override
  String get sportPadel => 'Padel';

  @override
  String get sportBasketball => 'Basketball';

  @override
  String get sportVolleyball => 'Volleyball';

  @override
  String get sportVideoGames => 'Video games';

  @override
  String get sportOther => 'Other';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelAmateur => 'Amateur';

  @override
  String get levelCompetitive => 'Competitive';

  @override
  String eventLevelValue(String level) {
    return 'Level: $level';
  }

  @override
  String get authLoginSubtitle => 'Sign in to play';

  @override
  String get authRegisterSubtitle => 'Create your account';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginAction => 'SIGN IN';

  @override
  String get registerAction => 'REGISTER';

  @override
  String get switchToRegister => 'Don’t have an account? Register';

  @override
  String get switchToLogin => 'Already have an account? Sign in';

  @override
  String get emailRequiredError => 'Enter an email address.';

  @override
  String get emailInvalidError => 'Enter a valid email address.';

  @override
  String get passwordRequiredError => 'Enter your password.';

  @override
  String get passwordLengthError =>
      'The password must contain at least 6 characters.';

  @override
  String get invalidEmailError => 'The email address is not valid.';

  @override
  String get invalidCredentialsError => 'Incorrect email or password.';

  @override
  String get emailAlreadyInUseError =>
      'An account already exists for this email.';

  @override
  String get weakPasswordError => 'The selected password is too weak.';

  @override
  String get networkError => 'Check your internet connection.';

  @override
  String get tooManyRequestsError =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get operationNotAllowedError => 'This sign-in method is not enabled.';

  @override
  String get authGenericError => 'The operation could not be completed.';

  @override
  String get databaseUpdateError => 'The database could not be updated.';

  @override
  String get unexpectedError => 'An unexpected error occurred.';

  @override
  String get nearbyEventsEmpty =>
      'No events nearby.\nBe the first to create one!';

  @override
  String get eventsLoadingError => 'Error while loading events.';

  @override
  String missingPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players needed',
      one: '1 player needed',
      zero: 'No players needed',
    );
    return '$_temp0';
  }

  @override
  String get changeProfilePhoto => 'Change profile photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get photoUpdated => 'Photo updated!';

  @override
  String get photoUploadError => 'Error while uploading the photo.';

  @override
  String get editUsername => 'Edit username';

  @override
  String get usernameHint => 'Choose your name...';

  @override
  String get editBio => 'Edit bio';

  @override
  String get bioHint => 'Tell us something about yourself...';

  @override
  String get noPublishedEvents => 'You haven’t published any events yet.';

  @override
  String get noJoinedEvents => 'You are not joining any events yet.';

  @override
  String get userNotFound => 'User not found';

  @override
  String get profileLoadingError => 'Error while loading the profile.';

  @override
  String get profileUnavailable => 'Profile unavailable.';

  @override
  String get defaultProfileBio => 'Sports enthusiast!';

  @override
  String get tapToEdit => 'Tap to edit';

  @override
  String get myAnnouncements => 'MY EVENTS';

  @override
  String get myParticipations => 'MY PARTICIPATIONS';

  @override
  String get logoutAction => 'SIGN OUT';

  @override
  String get editUsernameTooltip => 'Edit username';

  @override
  String get editBioTooltip => 'Edit bio';

  @override
  String get changePhotoTooltip => 'Change profile photo';

  @override
  String get newEvent => 'New event';

  @override
  String get eventTitleLabel => 'Title';

  @override
  String get eventPlaceLabel => 'Place (e.g. stadium)';

  @override
  String get eventDateTimeLabel => 'Date and time';

  @override
  String get eventDescriptionLabel => 'Description';

  @override
  String get missingPlayersLabel => 'Players needed';

  @override
  String get contactLabel => 'Contact (IG / WA)';

  @override
  String get categoryLabel => 'Category';

  @override
  String get levelLabel => 'Level';

  @override
  String get publishNow => 'Publish now';

  @override
  String get requiredEventFields =>
      'Enter a title, place, date, contact and number of players needed.';

  @override
  String get addressNotFound =>
      'Address not found; an approximate position was used.';

  @override
  String get eventPublished => 'Event published!';

  @override
  String get eventCreationError => 'The event could not be published.';

  @override
  String get eventDateMustBeFuture => 'Choose a future date and time.';

  @override
  String get eventExpired => 'This event has already ended.';

  @override
  String get signInToJoin => 'SIGN IN TO JOIN';

  @override
  String get joinEventButton => 'JOIN';

  @override
  String get leaveEventButton => 'LEAVE EVENT';

  @override
  String get eventFullButton => 'EVENT FULL';

  @override
  String get eventJoined => 'Participation confirmed!';

  @override
  String get eventLeft => 'Participation cancelled.';

  @override
  String get eventAlreadyJoined => 'You are already joining this event.';

  @override
  String get eventNotJoined => 'You are not among the participants.';

  @override
  String get eventFull => 'There are no places left.';

  @override
  String get eventUnavailable => 'This event is no longer available.';

  @override
  String get creatorCannotJoin =>
      'You are already the organizer of this event.';

  @override
  String get participationError => 'The participation could not be updated.';

  @override
  String distanceMeters(int distance) {
    return ' ($distance m away)';
  }

  @override
  String distanceKilometers(String distance) {
    return ' ($distance km away)';
  }

  @override
  String get descriptionLabel => 'Description:';

  @override
  String get noDescription => 'No description.';

  @override
  String get deleteAnnouncement => 'Delete event';

  @override
  String get deleteEventConfirmation =>
      'Are you sure you want to delete this event?';

  @override
  String get eventDeleted => 'Event deleted';

  @override
  String get deleteEventButton => 'DELETE EVENT';

  @override
  String get contactOrganizer => 'Contact the organizer';

  @override
  String writeToContact(String contact) {
    return 'Write to:\n\n$contact';
  }

  @override
  String get showContactButton => 'SHOW CONTACT';

  @override
  String get shareEventTooltip => 'Share event';

  @override
  String shareEventMessage(
    String title,
    String place,
    String date,
    String players,
  ) {
    return '🔥 Hey! There’s a game on PlayZone:\n\n🏆 $title\n📍 Where: $place\n🕒 When: $date\n👥 $players\n\nOpen PlayZone to join or contact the organizer!';
  }
}
