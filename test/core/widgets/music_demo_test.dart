import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/music_demo_screen.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

String _noteName(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('demo-note-name'))).data!;

StaffView _staff(WidgetTester tester) => tester.widget(find.byType(StaffView));

Finder _key(String code) =>
    find.byKey(ValueKey('piano-key-${Pitch.parse(code).midi}'));

Offset _bottom(WidgetTester tester, String code) =>
    tester.getRect(_key(code)).bottomCenter - const Offset(0, 12);

Future<void> _openDemo(WidgetTester tester, {Size? size}) async {
  useDeviceLocale(tester, 'en');
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size ?? const Size(384, 830);
  addTearDown(tester.view.reset);
  await pumpApp(tester, auth: FakeAuthRepository(user: testUser));
  await tapText(tester, 'Profile');
  await tapText(tester, 'Staff and piano demo');
}

void main() {
  setUp(useEmptyPreferences);

  testWidgets('opens from Profile, full screen', (tester) async {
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
