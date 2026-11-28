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
  String get previewNote =>
      'Botón temporal para ver la app. Las cuentas aún no están disponibles.';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginPlaceholder =>
      'Aquí podrás iniciar sesión con tu correo y contraseña.';

  @override
  String get loginPreview => 'Explorar la app';

  @override
  String get loginCreateAccount => 'Crear una cuenta';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get registerPlaceholder => 'Aquí podrás crear tu cuenta.';

  @override
  String get registerBackToLogin => 'Volver a iniciar sesión';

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
  String get profileOpenLogin => 'Abrir inicio de sesión';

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
}
