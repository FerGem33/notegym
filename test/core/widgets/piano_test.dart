import 'package:final_proyect/core/music/pitch.dart';
import 'package:final_proyect/core/widgets/piano/piano_keyboard.dart';
import 'package:final_proyect/core/widgets/piano/piano_layout.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/localized_host.dart';

const _c4 = Pitch(NoteLetter.c, 4);

/// One octave, 50 dp white keys.
const _size = Size(350, 200);

Finder _key(String code) =>
    find.byKey(ValueKey('piano-key-${Pitch.parse(code).midi}'));

PianoKeyFace _face(WidgetTester tester, String code) => tester.widget(
  find.descendant(of: _key(code), matching: find.byType(PianoKeyFace)),
);

class _Events {
  final log = <String>[];
}

Future<_Events> _pumpPiano(
  WidgetTester tester, {
  String language = 'en',
  Set<int> highlighted = const {},
  bool enabled = true,
}) async {
  final events = _Events();
  await tester.pumpWidget(
    localizedHost(
      language: language,
      Center(
        child: SizedBox.fromSize(
          size: _size,
          child: PianoKeyboard(
            lowest: _c4,
            highlighted: highlighted,
            enabled: enabled,
            onKeyDown: (pitch) => events.log.add('down ${pitch.code}'),
            onKeyUp: (pitch) => events.log.add('up ${pitch.code}'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return events;
}

/// The lower part of a white key, below the black ones.
Offset _white(WidgetTester tester, String code) =>
    tester.getRect(_key(code)).bottomCenter - const Offset(0, 20);

Offset _black(WidgetTester tester, String code) => tester.getCenter(_key(code));

void main() {
  group('layout', () {
    final layout = PianoLayout(size: _size, lowest: _c4, whiteKeys: 7);

    test('one octave: seven white and five black keys', () {
      expect(layout.whites.map((key) => key.pitch.code), [
        'C4',
        'D4',
        'E4',
        'F4',
        'G4',
        'A4',
        'B4',
      ]);
      expect(layout.blacks.map((key) => key.pitch.code), [
        'Cs4',
        'Ds4',
        'Fs4',
        'Gs4',
        'As4',
      ]);
    });

    test('black keys are on top; below them the white key answers', () {
      // The border between C and D.
      expect(layout.keyAt(const Offset(50, 10))!.pitch.code, 'Cs4');
      expect(layout.keyAt(const Offset(49, 180))!.pitch.code, 'C4');
      expect(layout.keyAt(const Offset(51, 180))!.pitch.code, 'D4');
      // No black key between E and F.
      expect(layout.keyAt(const Offset(149, 10))!.pitch.code, 'E4');
      expect(layout.keyAt(const Offset(400, 10)), isNull);
    });

    test('two octaves cross the octave number', () {
      final two = PianoLayout(
        size: const Size(700, 200),
        lowest: const Pitch(NoteLetter.c, 2),
        whiteKeys: 14,
      );
      expect(two.whites.last.pitch.code, 'B3');
      expect(two.blacks, hasLength(10));
    });

    test('no black key hangs past the last white key', () {
      final short = PianoLayout(size: _size, lowest: _c4, whiteKeys: 2);
      expect(short.blacks.map((key) => key.pitch.code), ['Cs4']);
    });

    // 8 dp of screen padding in the demo.
    test('white keys are at least 48 dp wide on a 360 dp phone', () {
      final phone = PianoLayout(
        size: const Size(352, 200),
        lowest: _c4,
        whiteKeys: 7,
      );
      expect(phone.whites.first.rect.width, greaterThanOrEqualTo(48));
    });
  });

  group('touch', () {
    testWidgets('press and release call back once each', (tester) async {
      final events = await _pumpPiano(tester);

      final finger = await tester.startGesture(_white(tester, 'E4'));
      await tester.pump();
      expect(events.log, ['down E4']);
      expect(_face(tester, 'E4').isPressed, isTrue);

      await finger.up();
      await tester.pump();
      expect(events.log, ['down E4', 'up E4']);
      expect(_face(tester, 'E4').isPressed, isFalse);
    });

    testWidgets('black keys report sharps', (tester) async {
      final events = await _pumpPiano(tester);
      await tester.tapAt(_black(tester, 'Fs4'));
      expect(events.log, ['down Fs4', 'up Fs4']);
    });

    testWidgets('several fingers hold several keys', (tester) async {
      final events = await _pumpPiano(tester);

      final c = await tester.startGesture(_white(tester, 'C4'), pointer: 1);
      final e = await tester.startGesture(_white(tester, 'E4'), pointer: 2);
      final g = await tester.startGesture(_white(tester, 'G4'), pointer: 3);
      final cs = await tester.startGesture(_black(tester, 'Cs4'), pointer: 4);
      await tester.pump();

      expect(events.log, ['down C4', 'down E4', 'down G4', 'down Cs4']);
      for (final code in ['C4', 'E4', 'G4', 'Cs4']) {
        expect(_face(tester, code).isPressed, isTrue, reason: code);
      }
      expect(_face(tester, 'D4').isPressed, isFalse);

      await e.up();
      await tester.pump();
      expect(events.log.last, 'up E4');
      expect(_face(tester, 'E4').isPressed, isFalse);
      expect(_face(tester, 'C4').isPressed, isTrue);

      await c.up();
      await g.up();
      await cs.up();
    });

    testWidgets('two fingers on one key sound it once', (tester) async {
      final events = await _pumpPiano(tester);

      final first = await tester.startGesture(_white(tester, 'D4'), pointer: 1);
      final second = await tester.startGesture(
        _white(tester, 'D4'),
        pointer: 2,
      );
      await first.up();
      await tester.pump();
      expect(events.log, ['down D4']);
      expect(_face(tester, 'D4').isPressed, isTrue);

      await second.up();
      expect(events.log, ['down D4', 'up D4']);
    });

    testWidgets('sliding keeps the first key', (tester) async {
      final events = await _pumpPiano(tester);

      final finger = await tester.startGesture(_white(tester, 'C4'));
      await finger.moveTo(_white(tester, 'A4'));
      await finger.up();

      expect(events.log, ['down C4', 'up C4']);
    });

    testWidgets('a cancelled touch releases its key', (tester) async {
      final events = await _pumpPiano(tester);

      final finger = await tester.startGesture(_white(tester, 'B4'));
      await finger.cancel();
      await tester.pump();

      expect(events.log, ['down B4', 'up B4']);
      expect(_face(tester, 'B4').isPressed, isFalse);
    });

    testWidgets('a disabled piano ignores presses', (tester) async {
      final events = await _pumpPiano(tester, enabled: false);
      await tester.tapAt(_white(tester, 'C4'));
      expect(events.log, isEmpty);
    });

    testWidgets('each new press gives a light haptic', (tester) async {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pumpPiano(tester);

      await tester.tapAt(_white(tester, 'C4'));

      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });
  });

  group('labels', () {
    List<String> visibleNames(WidgetTester tester) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(PianoKeyboard),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data!)
        .toList();

    testWidgets('letters in English, solfege in Spanish', (tester) async {
      await _pumpPiano(tester);
      expect(visibleNames(tester), ['C', 'D', 'E', 'F', 'G', 'A', 'B']);

      await _pumpPiano(tester, language: 'es');
      expect(visibleNames(tester), ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si']);
    });

    for (final (language, white, black) in [
      ('en', 'A 4', 'C sharp 4 or D flat 4'),
      ('es', 'La 4', 'Do sostenido 4 o Re bemol 4'),
    ]) {
      testWidgets('screen reader names and taps, $language', (tester) async {
        final semantics = tester.ensureSemantics();
        final events = await _pumpPiano(tester, language: language);

        expect(find.bySemanticsLabel(white), findsOneWidget);
        final node = tester.getSemantics(_key('Cs4'));
        expect(
          node,
          isSemantics(
            label: black,
            isButton: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );

        tester.semantics.tap(find.semantics.byLabel(white));
        expect(events.log, ['down A4', 'up A4']);
        semantics.dispose();
      });
    }

    testWidgets('a highlighted key has a mark and is announced selected', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpPiano(tester, highlighted: {Pitch.parse('A4').midi});

      expect(
        find.descendant(of: _key('A4'), matching: find.byIcon(Icons.circle)),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.circle), findsOneWidget);
      expect(
        tester.getSemantics(_key('A4')),
        isSemantics(label: 'A 4', isSelected: true),
      );
      semantics.dispose();
    });
  });
}
