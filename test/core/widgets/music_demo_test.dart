import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/audio/audio_engine.dart';
import 'package:final_proyect/core/audio/piano_samples.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/music_demo_screen.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_audio_engine.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

String _noteName(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('demo-note-name'))).data!;

StaffView _staff(WidgetTester tester) => tester.widget(find.byType(StaffView));

Finder _key(String code) =>
    find.byKey(ValueKey('piano-key-${Pitch.parse(code).midi}'));

Offset _bottom(WidgetTester tester, String code) =>
    tester.getRect(_key(code)).bottomCenter - const Offset(0, 12);

Future<FakeAudioEngine> _openDemo(
  WidgetTester tester, {
  Size? size,
  FakeAudioEngine? engine,
}) async {
  final audio = engine ?? FakeAudioEngine();
  useDeviceLocale(tester, 'en');
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size ?? const Size(384, 830);
  addTearDown(tester.view.reset);
  await pumpApp(
    tester,
    auth: FakeAuthRepository(user: testUser),
    audio: audio,
  );
  // No button leads here any more; only the debug route.
  await tapText(tester, 'Profile');
  routerOf(tester).go(Routes.musicDemo);
  await tester.pumpAndSettle();
  return audio;
}

SampleVoice _voice(String code) => PianoSamples.voiceFor(Pitch.parse(code));

void main() {
  setUp(useEmptyPreferences);

  testWidgets('the debug route opens full screen', (tester) async {
    await _openDemo(tester);

    expect(find.byType(MusicDemoScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(routerOf(tester).state.uri.path, Routes.musicDemo);
  });

  testWidgets('walks through every note of both reading ranges', (
    tester,
  ) async {
    await _openDemo(tester);

    for (final (clef, first, last) in [
      ('Treble', 'C 4', 'A 5'),
      ('Bass', 'E 2', 'C 4'),
    ]) {
      await tapText(tester, clef);
      expect(_noteName(tester), first);
      final seen = {_noteName(tester)};
      for (var i = 0; i < 12; i++) {
        await tapFinder(tester, find.byTooltip('Next note'));
        seen.add(_noteName(tester));
        expect(_staff(tester).note, isNotNull);
        // The piano follows, so the note's key is on screen.
        expect(_key(_staff(tester).note!.code), findsOneWidget);
      }
      expect(seen, hasLength(13));
      expect(_noteName(tester), last);
      // And wraps around.
      await tapFinder(tester, find.byTooltip('Next note'));
      expect(_noteName(tester), first);
      await tapFinder(tester, find.byTooltip('Previous note'));
      expect(_noteName(tester), last);
    }
  });

  testWidgets('keys write notes and show how many are held', (tester) async {
    await _openDemo(tester);

    final c = await tester.startGesture(_bottom(tester, 'C4'), pointer: 1);
    final e = await tester.startGesture(_bottom(tester, 'E4'), pointer: 2);
    await tester.pump();

    expect(find.text('Keys held (2): C 4, E 4'), findsOneWidget);
    expect(_staff(tester).note, Pitch.parse('E4'));

    await c.up();
    await e.up();
    await tester.pump();
    expect(find.text('No keys held'), findsOneWidget);
  });

  testWidgets('black keys can be written as sharps or flats', (tester) async {
    await _openDemo(tester);

    await tester.tapAt(tester.getCenter(_key('Cs4')));
    await tester.pump();
    expect(_noteName(tester), 'C sharp 4');

    await tapText(tester, 'Write black keys as flats');
    expect(_noteName(tester), 'D flat 4');
    expect(_staff(tester).note, Pitch.parse('Db4'));
  });

  testWidgets('says when a note does not fit the staff', (tester) async {
    await _openDemo(tester);
    await tapText(tester, 'Bass');
    await tapText(tester, '4');

    await tester.tapAt(_bottom(tester, 'B4'));
    await tester.pumpAndSettle();

    expect(find.text("This note doesn't fit on this staff."), findsOneWidget);
    expect(_staff(tester).note, isNull);
  });

  testWidgets('keys sound on touch down, including chords by hand', (
    tester,
  ) async {
    final audio = await _openDemo(tester);

    final c = await tester.startGesture(_bottom(tester, 'C4'), pointer: 1);
    // Before the finger lifts.
    expect(audio.plays, [_voice('C4')]);
    final g = await tester.startGesture(_bottom(tester, 'G4'), pointer: 2);
    expect(audio.plays, [_voice('C4'), _voice('G4')]);
    await c.up();
    await g.up();
    expect(audio.plays, hasLength(2));
  });

  testWidgets('lifting a finger fades only its note', (tester) async {
    final audio = await _openDemo(tester);

    final c = await tester.startGesture(_bottom(tester, 'C4'), pointer: 1);
    final g = await tester.startGesture(_bottom(tester, 'G4'), pointer: 2);
    await tester.pump(const Duration(seconds: 1));
    expect(audio.fades, isEmpty);

    await g.up();
    expect(audio.fades, [1]);
    await c.up();
    expect(audio.fades, [1, 0]);
  });

  testWidgets('a quick tap fades after the minimum', (tester) async {
    final audio = await _openDemo(tester);

    await tester.tapAt(_bottom(tester, 'D4'));
    expect(audio.fades, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));

    expect(audio.fades, [0]);
  });

  testWidgets('a screen reader tap is heard before it fades', (tester) async {
    final semantics = tester.ensureSemantics();
    final audio = await _openDemo(tester);

    // Sends the press and the release at once.
    tester.semantics.tap(find.semantics.byLabel('E 4'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(audio.plays, [_voice('E4')]);
    expect(audio.fades, isEmpty);

    await tester.pump(const Duration(milliseconds: 100));
    expect(audio.fades, [0]);
    semantics.dispose();
  });

  testWidgets('plays the staff note, an interval and a chord', (tester) async {
    final audio = await _openDemo(tester);
    // The staff note is chosen by the app, not by touching a key.
    await tapText(tester, 'Bass');
    expect(audio.plays, isEmpty);

    await tapText(tester, 'Play note');
    expect(audio.plays, [_voice('E2')]);

    audio.plays.clear();
    await tapText(tester, 'Play interval');
    await tester.pump(const Duration(seconds: 1));
    expect(audio.plays, [_voice('E2'), _voice('Gs2')]);

    await tapText(tester, 'Play chord');
    expect(audio.chords.single, [_voice('E2'), _voice('Gs2'), _voice('B2')]);

    await tapText(tester, 'Stop');
    expect(audio.log.last, 'stop');
  });

  testWidgets('going back stops the sound', (tester) async {
    final audio = await _openDemo(tester);
    await tapText(tester, 'Play interval');
    audio.log.clear();

    await tester.tap(find.byType(BackButton));
    await tester.pump();
    // Silenced while the screen is still animating out.
    expect(find.byType(MusicDemoScreen), findsOneWidget);
    expect(audio.sounds, contains('stop'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    expect(audio.sounds, contains('stop'));
    expect(audio.sounds, isNot(contains('play')));
    expect(audio.outputOpen, isFalse);
  });

  testWidgets('a load failure keeps the demo usable and can be retried', (
    tester,
  ) async {
    final audio = await _openDemo(
      tester,
      engine: FakeAudioEngine()..loadFails = true,
    );
    expect(find.text("Couldn't load the piano sounds"), findsOneWidget);
    expect(find.text('Play note'), findsNothing);

    // The piano still works, silently.
    await tester.tapAt(_bottom(tester, 'D4'));
    await tester.pump();
    expect(_noteName(tester), 'D 4');
    expect(audio.plays, isEmpty);

    audio.loadFails = false;
    await tapText(tester, 'Try again');
    await tapText(tester, 'Play note');
    expect(audio.plays, [_voice('D4')]);
  });

  testWidgets('says when a key has no sample', (tester) async {
    final audio = await _openDemo(tester, size: const Size(830, 384));
    await tapText(tester, '5');

    await tester.tapAt(_bottom(tester, 'B6'));
    await tester.pumpAndSettle();

    expect(find.text("There's no sound for this note."), findsOneWidget);
    expect(audio.plays, isEmpty);
  });

  testWidgets('wide screens show two octaves', (tester) async {
    await _openDemo(tester, size: const Size(830, 384));

    expect(_key('C4'), findsOneWidget);
    expect(_key('B5'), findsOneWidget);
    expect(
      tester.getSize(find.byType(PianoKeyboard)).height,
      greaterThanOrEqualTo(130),
    );
  });
}
