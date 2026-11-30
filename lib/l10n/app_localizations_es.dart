// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Práctica Musical';

  @override
  String get navLearn => 'Aprender';

  @override
  String get navRanking => 'Clasificación';

  @override
  String get navProfile => 'Perfil';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get loading => 'Cargando';

  @override
  String get retry => 'Reintentar';

  @override
  String get placeholderBadge => 'En desarrollo';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginCreateAccount => 'Crear una cuenta';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get learnSubtitle => 'Elige un modo de práctica';

  @override
  String get noteReadingTitle => 'Lectura de notas';

  @override
  String get noteReadingSummary => 'Lee notas en el pentagrama';

  @override
  String get noteReadingPlaceholder =>
      'Verás una nota en el pentagrama y responderás en un piano.';

  @override
  String get intervalsTitle => 'Intervalos';

  @override
  String get intervalsSummary => 'Reconoce intervalos de oído';

  @override
  String get intervalsPlaceholder =>
      'Escucharás dos notas e identificarás el intervalo.';

  @override
  String get chordsTitle => 'Acordes';

  @override
  String get chordsSummary => 'Reconoce el tipo de acorde de oído';

  @override
  String get chordsPlaceholder =>
      'Escucharás un acorde e identificarás su tipo.';

  @override
  String get previewResults => 'Ver pantalla de resultados';

  @override
  String get resultsTitle => 'Resultados de la ronda';

  @override
  String get resultsPlaceholder =>
      'Tu puntuación, precisión y XP aparecerán al terminar cada ronda.';

  @override
  String get backToLearn => 'Volver a Aprender';

  @override
  String get rankingTitle => 'Amigos y clasificación';

  @override
  String get rankingPlaceholder =>
      'Aquí aparecerán tus amigos y la clasificación semanal.';

  @override
  String get profileTitle => 'Perfil y estadísticas';

  @override
  String get profilePlaceholder =>
      'Aquí aparecerán tu progreso y tus estadísticas.';

  @override
  String get notFoundTitle => 'Pantalla no encontrada';

  @override
  String get notFoundMessage => 'Esta pantalla no existe.';

  @override
  String get galleryTitle => 'Componentes de interfaz';

  @override
  String get galleryButtons => 'Botones';

  @override
  String get galleryButtonDefault => 'Botón principal';

  @override
  String get galleryButtonLoading => 'Botón cargando';

  @override
  String get galleryButtonDisabled => 'Botón desactivado';

  @override
  String get galleryFields => 'Campos de texto';

  @override
  String get galleryFieldLabel => 'Campo de ejemplo';

  @override
  String get galleryFieldHint => 'Escribe algo';

  @override
  String get galleryFieldError => 'Mensaje de error de ejemplo';

  @override
  String get galleryStates => 'Vistas de estado';

  @override
  String get galleryEmptyTitle => 'Aún no hay nada';

  @override
  String get galleryEmptyMessage => 'Ejemplo de estado vacío.';

  @override
  String get galleryErrorTitle => 'Algo salió mal';

  @override
  String get galleryErrorMessage => 'Ejemplo de estado de error.';

  @override
  String get loginSubtitle => 'Practica leer y reconocer música';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get emailHint => 'tu@ejemplo.com';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get confirmPasswordLabel => 'Confirmar contraseña';

  @override
  String get nameLabel => 'Nombre visible';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get backToLogin => 'Volver a iniciar sesión';

  @override
  String get registerSubmit => 'Crear cuenta';

  @override
  String nameHelper(int min, int max) {
    return 'De $min a $max caracteres';
  }

  @override
  String passwordHelper(int min) {
    return 'Al menos $min caracteres, con una minúscula y un número';
  }

  @override
  String get registerNameNotSaved =>
      'Tu cuenta se creó, pero no se pudo guardar tu nombre.';

  @override
  String get resetTitle => 'Restablecer contraseña';

  @override
  String get resetInstructions =>
      'Escribe tu correo y te enviaremos un enlace para crear una contraseña nueva.';

  @override
  String get resetSubmit => 'Enviar enlace';

  @override
  String get resetSent =>
      'Si existe una cuenta con ese correo, pronto recibirás un enlace. Revisa también la carpeta de spam.';

  @override
  String get logOut => 'Cerrar sesión';

  @override
  String get accountNoName => 'Sin nombre visible';

  @override
  String get sessionErrorTitle => 'No se pudo cargar tu sesión';

  @override
  String get sessionErrorMessage =>
      'Inténtalo de nuevo. Si sigue fallando, cierra la app y vuelve a abrirla.';

  @override
  String get errorRequired => 'Este campo es obligatorio.';

  @override
  String get errorInvalidEmail => 'Escribe un correo válido.';

  @override
  String errorNameLength(int min, int max) {
    return 'Usa de $min a $max caracteres.';
  }

  @override
  String get errorNameCharacters => 'El nombre tiene caracteres no permitidos.';

  @override
  String errorPasswordTooShort(int min) {
    return 'Usa al menos $min caracteres.';
  }

  @override
  String get errorPasswordTooLong => 'La contraseña es demasiado larga.';

  @override
  String get errorPasswordLowercase => 'Agrega una letra minúscula.';

  @override
  String get errorPasswordNumber => 'Agrega un número.';

  @override
  String get errorPasswordMismatch => 'Las contraseñas no coinciden.';

  @override
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get errorEmailInUse =>
      'Ya existe una cuenta con este correo. Inicia sesión o restablece tu contraseña.';

  @override
  String get errorWeakPassword =>
      'La contraseña no cumple los requisitos. Elige otra.';

  @override
  String get errorUserDisabled => 'Esta cuenta está deshabilitada.';

  @override
  String get errorTooManyRequests =>
      'Demasiados intentos. Espera unos minutos e inténtalo de nuevo.';

  @override
  String get errorNetwork =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get errorNotAllowed =>
      'El acceso con correo no está disponible por ahora.';

  @override
  String get errorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get noteC => 'Do';

  @override
  String get noteD => 'Re';

  @override
  String get noteE => 'Mi';

  @override
  String get noteF => 'Fa';

  @override
  String get noteG => 'Sol';

  @override
  String get noteA => 'La';

  @override
  String get noteB => 'Si';

  @override
  String noteSharp(String note) {
    return '$note sostenido';
  }

  @override
  String noteFlat(String note) {
    return '$note bemol';
  }

  @override
  String noteWithOctave(String note, int octave) {
    return '$note $octave';
  }

  @override
  String noteEitherName(String first, String second) {
    return '$first o $second';
  }

  @override
  String get staffTrebleNote => 'Pentagrama en clave de sol con una nota';

  @override
  String get staffTrebleEmpty => 'Pentagrama en clave de sol vacío';

  @override
  String get staffBassNote => 'Pentagrama en clave de fa con una nota';

  @override
  String get staffBassEmpty => 'Pentagrama en clave de fa vacío';

  @override
  String get clefTreble => 'Sol';

  @override
  String get clefBass => 'Fa';

  @override
  String get musicDemoTitle => 'Demo de pentagrama y piano';

  @override
  String get demoPreviousNote => 'Nota anterior';

  @override
  String get demoNextNote => 'Nota siguiente';

  @override
  String get demoOutsideStaff => 'Esta nota no cabe en este pentagrama.';

  @override
  String get demoUseFlats => 'Escribir teclas negras como bemoles';

  @override
  String get demoNoKeysHeld => 'No hay teclas presionadas';

  @override
  String demoKeysHeld(int count, String names) {
    return 'Teclas presionadas ($count): $names';
  }

  @override
  String get demoOctave => 'Octava del piano';

  @override
  String get creditsButton => 'Créditos y licencias';

  @override
  String get creditsPiano =>
      'Sonidos de piano: Salamander Grand Piano V3 de Alexander Holm, CC BY 3.0 (creativecommons.org/licenses/by/3.0), con modificaciones.';

  @override
  String get audioErrorTitle => 'No se pudieron cargar los sonidos del piano';

  @override
  String get audioErrorMessage =>
      'Inténtalo de nuevo. Si sigue fallando, cierra la app y vuelve a abrirla.';

  @override
  String get demoPlayNote => 'Tocar nota';

  @override
  String get demoPlayInterval => 'Tocar intervalo';

  @override
  String get demoPlayChord => 'Tocar acorde';

  @override
  String get demoStop => 'Detener';

  @override
  String get demoNoSound => 'No hay sonido para esta nota.';
}
