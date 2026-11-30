import 'package:final_proyect/app/not_found_screen.dart';
import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/staff/melody_staff_line_view.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:final_proyect/features/melody/presentation/melody_card.dart';
import 'package:final_proyect/features/melody/presentation/melody_list_screen.dart';
import 'package:final_proyect/features/melody/presentation/melody_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_engine.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/fake_progress_repository.dart';
import '../../helpers/load_fonts.dart';
import '../../helpers/pump_app.dart';

final _notes = MelodyCatalog.odeToJoy.notes;

typedef _Fakes = ({FakeAudioEngine audio, FakeProgressRepository progress});

/// Opens a piece from Home through the list, by its name there; null stays on
/// the list. Without a profile unless [profiles] has one.
Future<_Fakes> _open(
  WidgetTester tester, {
  String? piece = 'Ode to Joy',
  String language = 'en',
  Size size = const Size(384, 830),
  FakeAudioEngine? engine,
  FakeProfileRepository? profiles,
}) async {
  final audio = engine ?? FakeAudioEngine();
  final progress = FakeProgressRepository();
  useDeviceLocale(tester, language);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(user: testUser),
    profiles: profiles,
    audio: audio,
    progress: progress,
  );
  await tapFinder(tester, find.byType(MelodyCard));
  if (piece != null) {
    await tapText(
      tester,
      language == 'es' && piece == 'Ode to Joy' ? 'Himno a la alegría' : piece,
    );
  }
  return (audio: audio, progress: progress);
}

/// The note the staff marks.
int _marked(WidgetTester tester) => tester
    .widget<MelodyStaffLineView>(find.byType(MelodyStaffLineView).first)
    .marked;

PianoKeyboard _piano(WidgetTester tester) =>
    tester.widget(find.byType(PianoKeyboard));

/// The names in the list, in its order.
const _names = {
  'en': [
    'Ode to Joy',
    'The Lantern Path',
    'Over the Ridge',
    'Morning Mood',
    'Minuet in G',
    'In the Hall of the Mountain King',
  ],
  'es': [
    'Himno a la alegría',
    'El sendero del farol',
    'Más allá de la loma',
    'La mañana',
    'Minueto en sol',
    'En la gruta del rey de la montaña',
  ],
};

/// Taps the key with the note's name in the octave on screen.
Future<void> _press(WidgetTester tester, Pitch note) async {
  final key = find.byKey(ValueKey('piano-key-${60 + note.midi % 12}'));
  final rect = tester.getRect(key);
  await tester.tapAt(rect.bottomCenter - const Offset(0, 10));
  await tester.pump();
}

Future<void> _playTo(
  WidgetTester tester,
  int end, {
  List<MelodyNote>? notes,
}) async {
  for (var i = 0; i < end; i++) {
    await _press(tester, (notes ?? _notes)[i].pitch);
  }
}

void main() {
  setUpAll(loadAppFonts);
  setUp(useEmptyPreferences);

  testWidgets('Home opens the list, with every piece and its notation', (
    tester,
  ) async {
    await _open(tester, piece: null, size: const Size(384, 1200));

    expect(find.byType(MelodyListScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final tops = [
      for (final name in _names['en']!) tester.getTopLeft(find.text(name)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('16 bars · 4/4 · natural notes only'), findsOneWidget);
    expect(
      find.text('16 bars · 3/4 · F sharp in the key signature'),
      findsOneWidget,
    );
    expect(find.text('8 bars · 6/8 · natural notes only'), findsOneWidget);
    expect(find.text('8 bars · 4/4 · sharps and flats'), findsOneWidget);
    expect(find.text('NoteGym original · composed with AI'), findsNWidgets(2));
  });

  testWidgets('back goes from a piece to the list, then to Home', (
    tester,
  ) async {
    await _open(tester, piece: 'Minuet in G');
    expect(
      find.text('Christian Petzold · first part, simple version'),
      findsOneWidget,
    );

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(MelodyListScreen), findsOneWidget);
    expect(find.byType(MelodyScreen), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('another piece, or the same again, starts from the beginning', (
    tester,
  ) async {
    await _open(tester);
    await _press(tester, Pitch.parse('E4'));
    expect(_marked(tester), 1);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tapText(tester, 'Quit');

    await tapText(tester, 'Ode to Joy');
    expect(_marked(tester), 0);
  });

  testWidgets('going straight to another piece starts it afresh', (
    tester,
  ) async {
    await _open(tester, piece: null);
    routerOf(tester).go(Routes.melodyPiece('ode_to_joy'));
    await tester.pumpAndSettle();
    await _playTo(tester, 3);

    routerOf(tester).go(Routes.melodyPiece('minuet_in_g'));
    await tester.pumpAndSettle();

    expect(find.text('Minuet in G'), findsOneWidget);
    expect(_marked(tester), 0);
    expect(
      find.text('1/${MelodyCatalog.minuetInG.notes.length}'),
      findsOneWidget,
    );
  });

  testWidgets('an unknown piece is not found', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester, auth: FakeAuthRepository(user: testUser));
    routerOf(tester).go(Routes.melodyPiece('unknown'));
    await tester.pumpAndSettle();
    expect(find.byType(NotFoundScreen), findsOneWidget);
    expect(find.byType(MelodyScreen), findsNothing);
  });

  for (final (position, piece) in MelodyCatalog.all.indexed) {
    testWidgets('${piece.id} can be heard whole and practiced whole', (
      tester,
    ) async {
      final name = _names['en']![position];
      final fakes = await _open(tester, piece: name);
      expect(find.text(name), findsOneWidget);

      await tester.tap(find.byTooltip('Listen'));
      final last = piece.timeline.last;
      await tester.pump(last.start);
      await tester.pumpAndSettle();
      expect(_marked(tester), piece.notes.length - 1);
      await tester.pump(last.length);
      await tester.pump();
      expect(fakes.audio.plays, [
        for (final note in piece.notes) PianoSamples.voiceFor(note.pitch),
      ]);
      expect(_marked(tester), 0);

      fakes.audio.plays.clear();
      await _playTo(tester, piece.notes.length, notes: piece.notes);
      await tester.pumpAndSettle();
      // Every key sounded as written, whatever octave the piano shows.
      expect(fakes.audio.plays, [
        for (final note in piece.notes) PianoSamples.voiceFor(note.pitch),
      ]);
      final count = piece.notes.length;
      expect(
        find.text('Right on the first try: $count of $count notes'),
        findsOneWidget,
      );
      expect(fakes.progress.rounds, isEmpty);
    });
  }

  testWidgets('a wrong key on a black note names it and shows its key', (
    tester,
  ) async {
    await _open(tester, piece: 'In the Hall of the Mountain King');
    final notes = MelodyCatalog.mountainKing.notes;
    final flat = notes.indexWhere((note) => note.pitch.code == 'Bb3');
    await _playTo(tester, flat, notes: notes);

    await _press(tester, Pitch.parse('B4'));
    await tester.pumpAndSettle();

    expect(find.text('Not quite. It was B flat.'), findsOneWidget);
    expect(_piano(tester).highlighted, {Pitch.parse('As4').midi});
  });

  testWidgets('opens from Home without a profile or progress', (tester) async {
    await _open(tester);

    expect(find.byType(MelodyScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Ode to Joy'), findsOneWidget);
    expect(find.text('Play the marked note. Take your time.'), findsOneWidget);
    expect(_marked(tester), 0);
    // Nothing is given away before a mistake.
    expect(_piano(tester).highlighted, isEmpty);
  });

  testWidgets('on Home it comes after the challenge, before the lessons', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(384, 1600);
    addTearDown(tester.view.reset);
    await pumpApp(
      tester,
      auth: FakeAuthRepository(user: testUser),
      profiles: FakeProfileRepository()
        ..user = emptyUser
        ..publicProfile = emptyPublicProfile,
    );

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    final order = [
      top('Daily challenge'),
      top('Free practice'),
      top('Melody'),
      top('Lesson path'),
    ];
    expect(order, [...order]..sort());
  });

  testWidgets('stays open when every lesson is still locked', (tester) async {
    await _open(
      tester,
      language: 'es',
      profiles: FakeProfileRepository()
        ..user = emptyUser
        ..publicProfile = emptyPublicProfile,
    );

    expect(find.text('Himno a la alegría'), findsOneWidget);
  });

  testWidgets('a wrong key shows the answer and stays on the note', (
    tester,
  ) async {
    final fakes = await _open(tester);

    await _press(tester, Pitch.parse('A4'));
    await tester.pumpAndSettle();

    expect(find.text('Not quite. It was E.'), findsOneWidget);
    expect(_marked(tester), 0);
    expect(_piano(tester).highlighted, {Pitch.parse('E4').midi});
    expect(fakes.audio.plays, [PianoSamples.voiceFor(Pitch.parse('A4'))]);

    await _press(tester, Pitch.parse('E4'));
    await tester.pumpAndSettle();
    expect(find.text("Correct! It's E."), findsOneWidget);
    expect(_marked(tester), 1);
    expect(_piano(tester).highlighted, isEmpty);
  });

  testWidgets('the low G is heard in its own octave', (tester) async {
    final fakes = await _open(tester);
    final low = _notes.indexWhere((note) => note.pitch.code == 'G3');

    await _playTo(tester, low);
    fakes.audio.plays.clear();
    await _press(tester, Pitch.parse('G3'));

    expect(fakes.audio.plays, [PianoSamples.voiceFor(Pitch.parse('G3'))]);
    expect(_marked(tester), low + 1);
    await tester.pumpAndSettle();
  });

  testWidgets('the music scrolls to keep the marked note in view', (
    tester,
  ) async {
    await _open(tester);

    await _playTo(tester, 50);
    await tester.pumpAndSettle();

    final area = tester.getRect(find.byType(SingleChildScrollView));
    final current = tester.getRect(
      find.bySemanticsLabel(RegExp('with the marked note')),
    );
    expect(current.top, greaterThanOrEqualTo(area.top));
    expect(current.bottom, lessThanOrEqualTo(area.bottom));
  });

  testWidgets('Listen plays the piece in time and marks each note', (
    tester,
  ) async {
    final fakes = await _open(tester);
    await _playTo(tester, 2);

    await tester.tap(find.byTooltip('Listen'));
    await tester.pump();
    expect(find.text('Listening…'), findsOneWidget);
    expect(_piano(tester).enabled, isFalse);
    expect(_marked(tester), 0);

    fakes.audio.plays.clear();
    await tester.pump(const Duration(milliseconds: 1800));
    expect(_marked(tester), 3);
    expect(fakes.audio.plays, [
      for (final note in _notes.getRange(1, 4))
        PianoSamples.voiceFor(note.pitch),
    ]);

    // Until the end: back to the note being practiced.
    await tester.pump(const Duration(seconds: 40));
    await tester.pump();
    expect(_marked(tester), 2);
    expect(_piano(tester).enabled, isTrue);
    expect(find.byTooltip('Listen'), findsOneWidget);
  });

  testWidgets('Stop silences it, and it can be heard again', (tester) async {
    final fakes = await _open(tester);

    await tester.tap(find.byTooltip('Listen'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byTooltip('Stop'));
    await tester.pump();
    final played = fakes.audio.plays.length;
    await tester.pump(const Duration(seconds: 3));

    expect(fakes.audio.plays, hasLength(played));
    expect(_marked(tester), 0);

    await tester.tap(find.byTooltip('Listen'));
    await tester.pump(const Duration(milliseconds: 700));
    // It starts from the beginning again.
    expect(_marked(tester), 1);
    await tester.tap(find.byTooltip('Stop'));
    await tester.pumpAndSettle();
  });

  testWidgets('leaving stops the sound', (tester) async {
    final fakes = await _open(tester);
    await tester.tap(find.byTooltip('Listen'));
    await tester.pump(const Duration(seconds: 1));
    fakes.audio.log.clear();

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.byType(MelodyListScreen), findsOneWidget);
    expect(fakes.audio.sounds, contains('stop'));
    expect(fakes.audio.sounds, isNot(contains('play')));
    expect(fakes.audio.outputOpen, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('going to the background stops listening', (tester) async {
    final fakes = await _open(tester);
    await tester.tap(find.byTooltip('Listen'));
    await tester.pump(const Duration(seconds: 1));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    await tester.pump();
    fakes.audio.log.clear();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 5));

    expect(fakes.audio.sounds, isNot(contains('play')));
    expect(find.byTooltip('Listen'), findsOneWidget);
  });

  testWidgets('leaving midway asks first', (tester) async {
    await _open(tester);
    await _playTo(tester, 1);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Leave this piece?'), findsOneWidget);

    await tapText(tester, 'Keep playing');
    expect(_marked(tester), 1);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tapText(tester, 'Quit');
    expect(find.byType(MelodyListScreen), findsOneWidget);
  });

  testWidgets('the whole piece ends in a summary and saves nothing', (
    tester,
  ) async {
    final fakes = await _open(
      tester,
      profiles: FakeProfileRepository()
        ..user = emptyUser
        ..publicProfile = emptyPublicProfile,
    );

    await _press(tester, Pitch.parse('C4'));
    await _playTo(tester, _notes.length);
    await tester.pumpAndSettle();

    expect(find.text('Piece finished'), findsOneWidget);
    expect(find.text('Right on the first try: 61 of 62 notes'), findsOneWidget);
    expect(find.text('1 mistake'), findsOneWidget);
    expect(find.byType(PianoKeyboard), findsNothing);
    expect(fakes.progress.rounds, isEmpty);

    await tapText(tester, 'Play again');
    expect(_marked(tester), 0);

    await _playTo(tester, _notes.length);
    await tester.pumpAndSettle();
    expect(find.text('No mistakes'), findsOneWidget);
    await tapText(tester, 'Back to pieces');
    expect(find.byType(MelodyListScreen), findsOneWidget);
    expect(fakes.progress.rounds, isEmpty);
  });

  testWidgets('without sound it can be practiced and retried', (tester) async {
    final engine = FakeAudioEngine()..loadFails = true;
    final fakes = await _open(tester, engine: engine);

    expect(find.text("Couldn't load the piano sounds"), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton).last).onPressed,
      isNull,
    );
    await _press(tester, Pitch.parse('E4'));
    expect(_marked(tester), 1);
    expect(fakes.audio.plays, isEmpty);

    engine.loadFails = false;
    await tapText(tester, 'Try again');
    await tester.tap(find.byTooltip('Listen'));
    await tester.pump();
    expect(fakes.audio.plays, hasLength(1));
    await tester.tap(find.byTooltip('Stop'));
    await tester.pumpAndSettle();
  });

  for (final language in ['en', 'es']) {
    for (final size in const [Size(320, 640), Size(740, 360)]) {
      testWidgets('no overflow with 2x text: $language, $size', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _open(tester, language: language, size: size);

        await _press(tester, Pitch.parse('C4'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'feedback');

        await tester.tap(find.byType(CloseButton));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'quit dialog');
        await tester.tap(find.byType(TextButton).first);
        await tester.pumpAndSettle();

        // The first line stays whole above the piano.
        final area = tester.getRect(find.byType(SingleChildScrollView));
        final line = tester.getRect(find.byType(MelodyStaffLineView).first);
        expect(line.top, greaterThanOrEqualTo(area.top - 1));
        expect(line.bottom, lessThanOrEqualTo(area.bottom + 1));

        await _playTo(tester, _notes.length);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'summary');
      });
    }
  }

  for (final language in ['en', 'es']) {
    for (final size in const [Size(320, 640), Size(740, 360)]) {
      testWidgets('list and pieces with 2x text: $language, $size', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _open(tester, language: language, size: size, piece: null);
        expect(tester.takeException(), isNull, reason: 'list');

        for (final piece in MelodyCatalog.all) {
          routerOf(tester).go(Routes.melodyPiece(piece.id));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: piece.id);
          final area = tester.getRect(find.byType(SingleChildScrollView));
          final line = tester.getRect(find.byType(MelodyStaffLineView).first);
          expect(
            line.top,
            greaterThanOrEqualTo(area.top - 1),
            reason: piece.id,
          );
          expect(
            line.bottom,
            lessThanOrEqualTo(area.bottom + 1),
            reason: piece.id,
          );
        }
      });
    }
  }

  testWidgets('the route works on its own', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester, auth: FakeAuthRepository(user: testUser));
    routerOf(tester).go(Routes.melodyPiece('minuet_in_g'));
    await tester.pumpAndSettle();
    expect(find.byType(MelodyScreen), findsOneWidget);
  });
}
