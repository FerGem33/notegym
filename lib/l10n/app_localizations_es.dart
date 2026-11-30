// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'NoteGym';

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
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginCreateAccount => 'Crear una cuenta';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get noteReadingTitle => 'Lectura de notas';

  @override
  String get intervalsTitle => 'Intervalos';

  @override
  String get intervalsSummary => 'Reconoce intervalos de oído';

  @override
  String get chordsTitle => 'Acordes';

  @override
  String get chordsSummary => 'Reconoce el tipo de acorde de oído';

  @override
  String get resultsTitle => 'Resultados de la ronda';

  @override
  String get backToLearn => 'Volver a Aprender';

  @override
  String get rankingTitle => 'Amigos y clasificación';

  @override
  String get profileTitle => 'Perfil y estadísticas';

  @override
  String get notFoundTitle => 'Pantalla no encontrada';

  @override
  String get notFoundMessage => 'Esta pantalla no existe.';

  @override
  String get loginSubtitle => 'Entrena tu lectura musical y tu oído';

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
      'Si existe una cuenta con ese correo, pronto recibirás un enlace. Revisa también la carpeta de correo no deseado.';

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
  String get clefTreble => 'sol';

  @override
  String get clefBass => 'fa';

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

  @override
  String get unitTreble => 'Clave de sol';

  @override
  String get unitBass => 'Clave de fa';

  @override
  String get unitAccidentals => 'Alteraciones';

  @override
  String get unitCompleted => 'Completada';

  @override
  String unitRounds(int done, int total) {
    return 'Rondas aprobadas: $done de $total';
  }

  @override
  String readingRules(int seconds, int percent, int answers) {
    return 'Cada ronda dura $seconds segundos. Se aprueba con $percent% o más y al menos $answers respuestas.';
  }

  @override
  String get readingTrebleSummary => 'Notas de Do4 a La5';

  @override
  String get readingBassSummary => 'Notas de Mi2 a Do4';

  @override
  String get readingAccidentalsSummary =>
      'Sostenidos y bemoles en ambas claves';

  @override
  String get readingQuestion => '¿Qué nota es?';

  @override
  String readingScore(int score, int run) {
    return 'Aciertos: $score · Seguidos: $run';
  }

  @override
  String secondsLeft(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Quedan $seconds segundos',
      one: 'Queda 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String answerCorrect(String note) {
    return '¡Correcto! Es $note.';
  }

  @override
  String answerWrong(String note) {
    return 'Incorrecto. Era $note.';
  }

  @override
  String get playWithoutSound => 'Jugar sin sonido';

  @override
  String get pausedTitle => 'En pausa';

  @override
  String get resume => 'Continuar';

  @override
  String get quitTitle => '¿Salir de la ronda?';

  @override
  String get quitMessage => 'Esta ronda no se guardará.';

  @override
  String get quitCancel => 'Seguir jugando';

  @override
  String get quitConfirm => 'Salir';

  @override
  String totalXp(int xp) {
    return '$xp XP';
  }

  @override
  String streakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Racha de $days días',
      one: 'Racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String dailyGoal(int xp, int goal) {
    return 'Hoy: $xp de $goal XP';
  }

  @override
  String weekXp(int xp) {
    return 'Esta semana: $xp XP';
  }

  @override
  String get progressErrorTitle => 'No se pudo cargar tu progreso';

  @override
  String get progressErrorMessage =>
      'Aún puedes practicar. Vuelve a intentarlo para ver tu progreso.';

  @override
  String get progressMissingTitle => 'Aún no hay progreso';

  @override
  String get progressMissingMessage =>
      'Tu perfil no está listo. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get resultsEmptyTitle => 'Aún no hay resultados';

  @override
  String get resultsEmptyMessage =>
      'Termina una ronda para ver tus resultados.';

  @override
  String resultsXp(int xp) {
    return '+$xp XP';
  }

  @override
  String resultsBonus(int xp) {
    return 'Incluye $xp XP de bono por precisión';
  }

  @override
  String resultsXpCap(int xp) {
    return '$xp XP es el máximo por ronda';
  }

  @override
  String resultsScore(int correct, int answered) {
    return 'Aciertos: $correct de $answered';
  }

  @override
  String resultsAccuracy(int percent) {
    return 'Precisión: $percent%';
  }

  @override
  String get resultsPassed => 'Ronda aprobada.';

  @override
  String resultsUnit(String unit, String status) {
    return '$unit: $status';
  }

  @override
  String resultsNotPassed(int percent, int answers) {
    return 'Para que cuente en la unidad, logra $percent% o más con al menos $answers respuestas.';
  }

  @override
  String get playAgain => 'Jugar otra vez';

  @override
  String get saving => 'Guardando…';

  @override
  String get saveSynced => 'Progreso guardado';

  @override
  String get saveWaiting =>
      'Guardado en este teléfono. Se sincronizará cuando tengas conexión.';

  @override
  String get saveFailed => 'No se pudo guardar esta ronda.';

  @override
  String get saveNothing => 'No hubo respuestas, así que no se guardó nada.';

  @override
  String get intervalMinorSecond => '2ª menor';

  @override
  String get intervalMajorSecond => '2ª mayor';

  @override
  String get intervalMinorThird => '3ª menor';

  @override
  String get intervalMajorThird => '3ª mayor';

  @override
  String get intervalPerfectFourth => '4ª justa';

  @override
  String get intervalTritone => 'Tritono';

  @override
  String get intervalPerfectFifth => '5ª justa';

  @override
  String get intervalMinorSixth => '6ª menor';

  @override
  String get intervalMajorSixth => '6ª mayor';

  @override
  String get intervalMinorSeventh => '7ª menor';

  @override
  String get intervalMajorSeventh => '7ª mayor';

  @override
  String get intervalOctave => 'Octava';

  @override
  String intervalsRules(int questions, int percent) {
    return 'Cada ronda tiene $questions intervalos, con la nota grave primero. Se aprueba con $percent% o más.';
  }

  @override
  String intervalsLevel(int level, int total) {
    return 'Nivel $level de $total';
  }

  @override
  String get intervalsMore => 'Aprueba una ronda para agregar más intervalos.';

  @override
  String get startRound => 'Empezar ronda';

  @override
  String get intervalQuestion => '¿Qué intervalo es?';

  @override
  String get earHint =>
      'Sube el volumen multimedia. Escúchalo las veces que necesites.';

  @override
  String get replay => 'Repetir';

  @override
  String intervalCorrect(String interval) {
    return '¡Correcto! Respuesta: $interval.';
  }

  @override
  String intervalWrong(String interval) {
    return 'Incorrecto. La respuesta era: $interval.';
  }

  @override
  String get nextQuestion => 'Siguiente';

  @override
  String get seeResults => 'Ver resultados';

  @override
  String questionOf(int number, int total) {
    return 'Pregunta $number de $total';
  }

  @override
  String get optionCorrect => 'respuesta correcta';

  @override
  String get optionWrong => 'tu respuesta, incorrecta';

  @override
  String get chordMajor => 'Mayor';

  @override
  String get chordMinor => 'Menor';

  @override
  String get chordDiminished => 'Disminuido';

  @override
  String get chordAugmented => 'Aumentado';

  @override
  String chordsRules(int questions, int percent) {
    return 'Cada ronda tiene $questions acordes, con sus tres notas a la vez. Se aprueba con $percent% o más.';
  }

  @override
  String get chordsQualities => 'Tipos de acorde';

  @override
  String get chordQuestion => '¿Qué tipo de acorde es?';

  @override
  String chordCorrect(String quality) {
    return '¡Correcto! El acorde es $quality.';
  }

  @override
  String chordWrong(String quality) {
    return 'Incorrecto. El acorde era $quality.';
  }

  @override
  String get pathTitle => 'Ruta de lecciones';

  @override
  String get lessonCurrent => 'Continúa aquí';

  @override
  String lessonLocked(String unit) {
    return 'Completa $unit para desbloquearla';
  }

  @override
  String get lockedTitle => 'Lección bloqueada';

  @override
  String lockedMessage(String unit) {
    return 'Completa $unit para desbloquear esta lección.';
  }

  @override
  String get lockedUnknownMessage =>
      'Se necesita tu progreso para abrir esta lección. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get dailyGoalReached => 'Meta diaria cumplida';

  @override
  String get challengeTitle => 'Reto diario';

  @override
  String challengeRules(int notes, int seconds, int percent, int xp) {
    return '$notes notas en $seconds segundos. Respóndelas todas con $percent% o más y gana +$xp XP.';
  }

  @override
  String get challengeStart => 'Empezar reto';

  @override
  String get challengeDone => 'Completado hoy. Vuelve mañana por uno nuevo.';

  @override
  String challengeNoteOf(int number, int total) {
    return 'Nota $number de $total';
  }

  @override
  String get challengeCompleted => '¡Reto diario completado!';

  @override
  String get challengeAlreadyRewarded =>
      'Ya ganaste la recompensa del reto de hoy.';

  @override
  String challengeNotCompleted(int notes, int percent) {
    return 'Para ganar la recompensa, responde las $notes notas con $percent% o más.';
  }

  @override
  String resultsChallengeReward(int xp) {
    return 'Incluye la recompensa de $xp XP del reto diario';
  }

  @override
  String get debugUnlockAll => 'Depuración: desbloquear todas las lecciones';

  @override
  String get rankingWeekTitle => 'Esta semana';

  @override
  String get rankingWeekNote =>
      'XP ganado esta semana. La semana empieza el lunes a las 00:00 UTC.';

  @override
  String rankingYou(String name) {
    return '$name (tú)';
  }

  @override
  String rankingXp(int xp) {
    return '$xp XP';
  }

  @override
  String rankingPosition(int rank) {
    return 'Puesto $rank';
  }

  @override
  String get rankingRowLoading => 'Cargando XP…';

  @override
  String get rankingRowUnavailable => 'No se pudo cargar el XP';

  @override
  String get rankingNoFriendsTitle => 'Aún no tienes amigos';

  @override
  String get rankingNoFriendsMessage =>
      'Comparte tu código de amigo o agrega a alguien con el suyo para comparar la semana.';

  @override
  String get friendsErrorTitle => 'No se pudieron cargar tus amigos';

  @override
  String get connectionRetryMessage =>
      'Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get friendsWaiting => 'Esperando conexión para consultar tus amigos…';

  @override
  String get friendCodeTitle => 'Tu código de amigo';

  @override
  String get friendCodeHint => 'Compártelo para que te envíen solicitudes.';

  @override
  String friendCodeSpoken(String code) {
    return 'Tu código de amigo: $code';
  }

  @override
  String get friendCodeCopy => 'Copiar código';

  @override
  String get friendCodeCopied => 'Código copiado';

  @override
  String get addFriendTitle => 'Agregar un amigo';

  @override
  String get addFriendLabel => 'Código de tu amigo';

  @override
  String addFriendHelper(int length) {
    return '$length letras y números';
  }

  @override
  String get addFriendSubmit => 'Enviar solicitud';

  @override
  String requestSent(String name) {
    return 'Solicitud enviada a $name.';
  }

  @override
  String get requestsIncomingTitle => 'Solicitudes de amistad';

  @override
  String get requestsOutgoingTitle => 'Solicitudes enviadas';

  @override
  String get requestPending => 'Esperando respuesta';

  @override
  String get requestAccept => 'Aceptar';

  @override
  String get requestDecline => 'Rechazar';

  @override
  String get requestCancel => 'Cancelar solicitud';

  @override
  String friendRemove(String name) {
    return 'Eliminar a $name';
  }

  @override
  String friendRemoveTitle(String name) {
    return '¿Eliminar a $name?';
  }

  @override
  String get friendRemoveMessage => 'Dejarán de ver el XP semanal del otro.';

  @override
  String get friendRemoveConfirm => 'Eliminar';

  @override
  String get cancel => 'Cancelar';

  @override
  String friendErrorCodeFormat(int length) {
    return 'El código tiene $length letras y números, sin 0, O, 1, I ni L.';
  }

  @override
  String get friendErrorOwnCode => 'Ese es tu propio código.';

  @override
  String get friendErrorNotFound =>
      'Nadie tiene ese código. Revísalo e inténtalo de nuevo.';

  @override
  String get friendErrorAlreadyFriends => 'Ya son amigos.';

  @override
  String get friendErrorAlreadySent =>
      'Ya le enviaste una solicitud a esa persona.';

  @override
  String get friendErrorAlreadyReceived =>
      'Esa persona ya te envió una solicitud. Acéptala arriba.';

  @override
  String friendErrorLimit(int limit) {
    return 'Llegaste al límite de $limit amigos y solicitudes enviadas.';
  }

  @override
  String friendErrorFull(int limit) {
    return 'Ya tienes $limit amigos, el máximo permitido.';
  }

  @override
  String get friendErrorNotReady =>
      'Tu perfil o tu lista de amigos aún no está listo.';

  @override
  String get friendErrorRejected =>
      'No se pudo hacer. Puede que algo acabe de cambiar; revisa tu lista e inténtalo de nuevo.';

  @override
  String get statsUnitsTitle => 'Lecciones';

  @override
  String get statsPracticeTitle => 'Precisión';

  @override
  String statsAnswers(int correct, int attempts, int percent) {
    return '$correct de $attempts correctas · $percent%';
  }

  @override
  String get statsNoAnswers => 'Aún sin practicar';

  @override
  String get statsEmptyTitle => 'Aún no hay estadísticas';

  @override
  String get statsEmptyMessage =>
      'Termina una ronda para ver tu precisión y tus puntos débiles.';

  @override
  String get statsErrorTitle => 'No se pudieron cargar tus estadísticas';

  @override
  String get weakSpotsTitle => 'Puntos débiles';

  @override
  String weakSpotsRule(int attempts, int percent) {
    return 'Respondidos al menos $attempts veces con menos del $percent% de aciertos.';
  }

  @override
  String get weakSpotsNone =>
      'Por ahora no tienes puntos débiles. ¡Bien hecho!';

  @override
  String get weakSpotsNotEnough =>
      'Sigue practicando: aún no hay suficientes respuestas para detectar puntos débiles.';

  @override
  String weakSpotReading(String note, String clef) {
    return '$note · clave de $clef';
  }

  @override
  String weakSpotInterval(String name) {
    return 'Intervalo: $name';
  }

  @override
  String weakSpotChord(String name) {
    return 'Acorde: $name';
  }

  @override
  String weakSpotConfused(String answer) {
    return 'Sueles responder: $answer';
  }

  @override
  String get accountTitle => 'Cuenta';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountWarning =>
      'Se eliminarán para siempre tu cuenta, XP, racha, avance en las lecciones, estadísticas, código de amigo, amigos y solicitudes. No se puede deshacer.';

  @override
  String get deleteAccountPassword => 'Escribe tu contraseña para confirmar.';

  @override
  String get deleteAccountSubmit => 'Eliminar mi cuenta';

  @override
  String get deleteAccountProgress =>
      'Eliminando tu cuenta. No cierres la app.';

  @override
  String get deleteAccountWrongPassword => 'Contraseña incorrecta.';

  @override
  String get deleteAccountPartial =>
      'No se terminó de eliminar y puede que ya se hayan borrado algunos datos. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get accountDeleted => 'Tu cuenta se eliminó.';

  @override
  String get freePracticeTitle => 'Práctica libre';

  @override
  String get melodyTitle => 'Melodía';

  @override
  String get melodyCardSummary =>
      'Lee y toca piezas cortas. Siempre abierto; no da XP.';

  @override
  String get pieceOdeToJoy => 'Himno a la alegría';

  @override
  String get pieceOdeToJoyCredit => 'Ludwig van Beethoven · versión sencilla';

  @override
  String get melodyListen => 'Escuchar';

  @override
  String get melodyStop => 'Detener';

  @override
  String get melodyListening => 'Escuchando…';

  @override
  String get melodyPrompt => 'Toca la nota marcada. Sin prisa.';

  @override
  String melodyStaffLine(int number, int total) {
    return 'Música en clave de sol, línea $number de $total';
  }

  @override
  String melodyStaffCurrentLine(int number, int total) {
    return 'Música en clave de sol, línea $number de $total, con la nota marcada';
  }

  @override
  String get melodyQuitTitle => '¿Salir de esta pieza?';

  @override
  String get melodyQuitMessage =>
      'La próxima vez empezarás desde el principio.';

  @override
  String get melodyDoneTitle => 'Pieza terminada';

  @override
  String melodyFirstTry(int correct, int total) {
    return 'Acertadas a la primera: $correct de $total notas';
  }

  @override
  String melodyMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
      zero: 'Sin errores',
    );
    return '$_temp0';
  }

  @override
  String get melodyNothingSaved =>
      'Es práctica libre: no se guarda nada ni cuenta para tu racha.';

  @override
  String get melodyListIntro =>
      'Elige una pieza para escucharla y tocarla nota por nota.';

  @override
  String melodyDetails(int bars, String time, String signs) {
    return '$bars compases · $time · $signs';
  }

  @override
  String get melodyNaturalsOnly => 'solo notas naturales';

  @override
  String get melodyKeyOneSharp => 'Fa sostenido en la armadura';

  @override
  String get melodyWithAccidentals => 'sostenidos y bemoles';

  @override
  String get melodyBackToList => 'Volver a las piezas';

  @override
  String get pieceLanternPath => 'El sendero del farol';

  @override
  String get pieceOverTheRidge => 'Más allá de la loma';

  @override
  String get pieceOriginalCredit => 'Original de NoteGym · compuesta con IA';

  @override
  String get pieceMorningMood => 'La mañana';

  @override
  String get pieceMorningMoodCredit =>
      'Edvard Grieg · tema inicial, versión sencilla';

  @override
  String get pieceMinuetInG => 'Minueto en sol';

  @override
  String get pieceMinuetInGCredit =>
      'Christian Petzold · primera parte, versión sencilla';

  @override
  String get pieceMountainKing => 'En la gruta del rey de la montaña';

  @override
  String get pieceMountainKingCredit =>
      'Edvard Grieg · tema principal, versión sencilla';
}
