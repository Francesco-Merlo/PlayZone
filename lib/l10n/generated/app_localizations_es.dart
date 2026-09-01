// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'PlayZone';

  @override
  String get languageTooltip => 'Cambiar idioma';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageFrench => 'Francés';

  @override
  String get languageGerman => 'Alemán';

  @override
  String get createEvent => 'CREAR';

  @override
  String get mapTab => 'Mapa';

  @override
  String get eventsTab => 'Eventos';

  @override
  String get profileTab => 'Perfil';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get saveAction => 'Guardar';

  @override
  String get closeAction => 'Cerrar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String get sportAll => 'Todos';

  @override
  String get sportFootball => 'Fútbol';

  @override
  String get sportTennis => 'Tenis';

  @override
  String get sportPadel => 'Pádel';

  @override
  String get sportBasketball => 'Baloncesto';

  @override
  String get sportVolleyball => 'Voleibol';

  @override
  String get sportVideoGames => 'Videojuegos';

  @override
  String get sportOther => 'Otro';

  @override
  String get levelBeginner => 'Principiante';

  @override
  String get levelAmateur => 'Aficionado';

  @override
  String get levelCompetitive => 'Competitivo';

  @override
  String eventLevelValue(String level) {
    return 'Nivel: $level';
  }

  @override
  String get authLoginSubtitle => 'Inicia sesión para jugar';

  @override
  String get authRegisterSubtitle => 'Crea tu cuenta';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get loginAction => 'INICIAR SESIÓN';

  @override
  String get registerAction => 'REGISTRARSE';

  @override
  String get switchToRegister => '¿No tienes una cuenta? Regístrate';

  @override
  String get switchToLogin => '¿Ya tienes una cuenta? Inicia sesión';

  @override
  String get emailRequiredError => 'Introduce una dirección de correo.';

  @override
  String get emailInvalidError => 'Introduce una dirección de correo válida.';

  @override
  String get passwordRequiredError => 'Introduce la contraseña.';

  @override
  String get passwordLengthError =>
      'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get invalidEmailError => 'La dirección de correo no es válida.';

  @override
  String get invalidCredentialsError => 'Correo o contraseña incorrectos.';

  @override
  String get emailAlreadyInUseError => 'Ya existe una cuenta con este correo.';

  @override
  String get weakPasswordError => 'La contraseña elegida es demasiado débil.';

  @override
  String get networkError => 'Comprueba tu conexión a Internet.';

  @override
  String get tooManyRequestsError =>
      'Demasiados intentos. Inténtalo de nuevo en unos minutos.';

  @override
  String get operationNotAllowedError =>
      'Este método de acceso no está habilitado.';

  @override
  String get authGenericError => 'No se pudo completar la operación.';

  @override
  String get databaseUpdateError => 'No se pudo actualizar la base de datos.';

  @override
  String get unexpectedError => 'Se produjo un error inesperado.';

  @override
  String get nearbyEventsEmpty =>
      'No hay eventos cerca.\n¡Sé el primero en crear uno!';

  @override
  String get eventsLoadingError => 'Error al cargar los eventos.';

  @override
  String missingPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count jugadores',
      one: 'Falta 1 jugador',
      zero: 'No faltan jugadores',
    );
    return '$_temp0';
  }

  @override
  String get changeProfilePhoto => 'Cambiar foto de perfil';

  @override
  String get takePhoto => 'Hacer una foto';

  @override
  String get chooseFromGallery => 'Elegir de la galería';

  @override
  String get photoUpdated => '¡Foto actualizada!';

  @override
  String get photoUploadError => 'Error al subir la foto.';

  @override
  String get editUsername => 'Editar nombre de usuario';

  @override
  String get usernameHint => 'Elige tu nombre...';

  @override
  String get editBio => 'Editar biografía';

  @override
  String get bioHint => 'Cuéntanos algo sobre ti...';

  @override
  String get noPublishedEvents => 'Todavía no has publicado ningún evento.';

  @override
  String get noJoinedEvents => 'Todavía no participas en ningún evento.';

  @override
  String get userNotFound => 'Usuario no encontrado';

  @override
  String get profileLoadingError => 'Error al cargar el perfil.';

  @override
  String get profileUnavailable => 'Perfil no disponible.';

  @override
  String get defaultProfileBio => '¡Apasionado del deporte!';

  @override
  String get tapToEdit => 'Toca para editar';

  @override
  String get myAnnouncements => 'MIS EVENTOS';

  @override
  String get myParticipations => 'MIS PARTICIPACIONES';

  @override
  String get logoutAction => 'CERRAR SESIÓN';

  @override
  String get editUsernameTooltip => 'Editar nombre de usuario';

  @override
  String get editBioTooltip => 'Editar biografía';

  @override
  String get changePhotoTooltip => 'Cambiar foto de perfil';

  @override
  String get newEvent => 'Nuevo evento';

  @override
  String get eventTitleLabel => 'Título';

  @override
  String get eventPlaceLabel => 'Lugar (p. ej., estadio)';

  @override
  String get eventDateTimeLabel => 'Fecha y hora';

  @override
  String get eventDescriptionLabel => 'Descripción';

  @override
  String get missingPlayersLabel => 'Jugadores necesarios';

  @override
  String get contactLabel => 'Contacto (IG / WA)';

  @override
  String get categoryLabel => 'Categoría';

  @override
  String get levelLabel => 'Nivel';

  @override
  String get publishNow => 'Publicar ahora';

  @override
  String get requiredEventFields =>
      'Introduce título, lugar, fecha, contacto y jugadores necesarios.';

  @override
  String get addressNotFound =>
      'No se encontró la dirección; se usó una posición aproximada.';

  @override
  String get eventPublished => '¡Evento publicado!';

  @override
  String get eventCreationError => 'No se pudo publicar el evento.';

  @override
  String get eventDateMustBeFuture => 'Elige una fecha y una hora futuras.';

  @override
  String get eventExpired => 'Este evento ya ha terminado.';

  @override
  String get signInToJoin => 'INICIA SESIÓN PARA PARTICIPAR';

  @override
  String get joinEventButton => 'PARTICIPAR';

  @override
  String get leaveEventButton => 'CANCELAR PARTICIPACIÓN';

  @override
  String get eventFullButton => 'EVENTO COMPLETO';

  @override
  String get eventJoined => '¡Participación confirmada!';

  @override
  String get eventLeft => 'Participación cancelada.';

  @override
  String get eventAlreadyJoined => 'Ya participas en este evento.';

  @override
  String get eventNotJoined => 'No apareces entre los participantes.';

  @override
  String get eventFull => 'No quedan plazas disponibles.';

  @override
  String get eventUnavailable => 'Este evento ya no está disponible.';

  @override
  String get creatorCannotJoin => 'Ya eres el organizador de este evento.';

  @override
  String get participationError => 'No se pudo actualizar la participación.';

  @override
  String distanceMeters(int distance) {
    return ' (a $distance m de ti)';
  }

  @override
  String distanceKilometers(String distance) {
    return ' (a $distance km de ti)';
  }

  @override
  String get descriptionLabel => 'Descripción:';

  @override
  String get noDescription => 'Sin descripción.';

  @override
  String get deleteAnnouncement => 'Eliminar evento';

  @override
  String get deleteEventConfirmation =>
      '¿Seguro que quieres eliminar este evento?';

  @override
  String get eventDeleted => 'Evento eliminado';

  @override
  String get deleteEventButton => 'ELIMINAR EVENTO';

  @override
  String get contactOrganizer => 'Contactar con el organizador';

  @override
  String writeToContact(String contact) {
    return 'Escribe a:\n\n$contact';
  }

  @override
  String get showContactButton => 'MOSTRAR CONTACTO';

  @override
  String get shareEventTooltip => 'Compartir evento';

  @override
  String shareEventMessage(
    String title,
    String place,
    String date,
    String players,
  ) {
    return '🔥 ¡Hay un partido en PlayZone!\n\n🏆 $title\n📍 Dónde: $place\n🕒 Cuándo: $date\n👥 $players\n\n¡Abre PlayZone para unirte o contacta con el organizador!';
  }
}
