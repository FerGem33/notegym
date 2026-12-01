// Renders the README screenshots: the app's real screens with made-up data and
// fakes in place of Firebase and audio. Not part of the test suite. Run from
// the repository root:
//
//   flutter test tool/screenshots/screenshots_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:final_proyect/core/widgets/exercise/answer_option.dart';
import 'package:final_proyect/core/widgets/exercise/ear_round_flow.dart';
import 'package:final_proyect/core/widgets/staff/staff_view.dart';
import 'package:final_proyect/features/melody/presentation/melody_card.dart';
import 'package:final_proyect/features/note_reading/domain/reading_content.dart';
import 'package:final_proyect/features/profile/domain/profile_models.dart';
import 'package:final_proyect/features/progress/domain/skill_stat.dart';
import 'package:final_proyect/features/progress/domain/unit_id.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/helpers/fake_auth_repository.dart';
import '../../test/helpers/fake_friends_repository.dart';
import '../../test/helpers/fake_profile_repository.dart';
import '../../test/helpers/fake_progress_repository.dart';
import '../../test/helpers/fake_skill_stats_repository.dart';
import '../../test/helpers/load_fonts.dart';
import '../../test/helpers/pump_app.dart';

const _size = Size(384, 830);
const _ratio = 2.0;

// Sample data for an invented user. The default test clock is in week 48.
const _user = UserProfile(
  displayName: 'Ana',
  language: 'en',
  totalXp: 640,
  streakCount: 5,
  lastPracticeDate: '2026-11-28',
  dailyXp: 34,
  dailyDate: '2026-11-28',
  unitProgress: {
    UnitId.treble: 3,
    UnitId.bass: 3,
    UnitId.accidentals: 3,
    UnitId.intervals: 1,
  },
);

// Chords opens only after Intervals.
const _allOpen = UserProfile(
  displayName: 'Ana',
  language: 'en',
  unitProgress: {
    UnitId.treble: 3,
    UnitId.bass: 3,
    UnitId.accidentals: 3,
    UnitId.intervals: 3,
  },
);

PublicProfile _public(String name, int xp) => PublicProfile(
  displayName: name,
  friendCode: 'K7MWX3QP',
  weekId: '2026-W48',
  weeklyXp: xp,
);

Future<void> _loadIcons() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final bytes = File(
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytesSync();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

/// Answers the save, so the results show a synced round.
late FakeProgressRepository _progress;

Future<void> _start(
  WidgetTester tester, {
  UserProfile user = _user,
  bool signedIn = true,
  String language = 'en',
}) async {
  useDeviceLocale(tester, language);
  tester.view.devicePixelRatio = _ratio;
  tester.view.physicalSize = _size * _ratio;
  // Room for a status bar.
  tester.view.padding = const FakeViewPadding(top: 24 * _ratio);
  addTearDown(tester.view.reset);
  final profiles = FakeProfileRepository()
    ..user = user
    ..publicProfile = _public('Ana', 180)
    ..others['2'] = _public('Beto', 240)
    ..others['3'] = _public('Carla', 150)
    ..others['4'] = _public('Diego', 90);
  final friends = FakeFriendsRepository()
    ..add(friendshipWith('2', 'Beto'))
    ..add(friendshipWith('3', 'Carla'))
    ..add(friendshipWith('4', 'Diego'));
  final stats = FakeSkillStatsRepository()
    ..stats = const [
      SkillStat(skillId: 'read_treble_C4', attempts: 40, correct: 37),
      SkillStat(skillId: 'read_bass_Bb2', attempts: 8, correct: 4),
      SkillStat(
        skillId: 'interval_M3',
        attempts: 12,
        correct: 7,
        confusions: {'P4': 4},
      ),
      SkillStat(skillId: 'interval_P5', attempts: 20, correct: 18),
      SkillStat(
        skillId: 'chord_dim',
        attempts: 10,
        correct: 6,
        confusions: {'min': 3},
      ),
      SkillStat(skillId: 'chord_maj', attempts: 15, correct: 14),
    ];
  await pumpApp(
    tester,
    auth: FakeAuthRepository(user: signedIn ? testUser : null),
    profiles: profiles,
    friends: friends,
    stats: stats,
    progress: _progress = FakeProgressRepository()..user = user,
  );
}

Future<void> _pass(WidgetTester tester, Duration time) async {
  const step = Duration(milliseconds: 100);
  for (var done = Duration.zero; done < time; done += step) {
    await tester.pump(step);
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final image = await layer.toImage(Offset.zero & (_size * _ratio));
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/screenshots/$name.png')
        .writeAsBytesSync(png!.buffer.asUint8List());
    image.dispose();
  });
}

/// Taps the right key for the note on the staff.
Future<void> _answerNote(WidgetTester tester) async {
  final staff = tester.widget<StaffView>(find.byType(StaffView));
  final midi = 60 + ReadingQuestion(staff.clef, staff.note!).keyClass % 12;
  final rect = tester.getRect(find.byKey(ValueKey('piano-key-$midi')));
  await tester.tapAt(Offset(rect.center.dx, rect.bottom - 8));
  await tester.pump();
}

void _shoot(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    debugDisableShadows = false;
    try {
      await body(tester);
      await _shot(tester, name);
    } finally {
      debugDisableShadows = true;
    }
  });
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await _loadIcons();
  });
  setUp(useEmptyPreferences);

  _shoot('login', (tester) => _start(tester, signedIn: false));
  _shoot('register', (tester) async {
    await _start(tester, signedIn: false);
    await tapText(tester, 'Create an account');
  });
  _shoot('home', _start);
  _shoot('lesson-path', (tester) async {
    await _start(tester);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await tester.pumpAndSettle();
  });
  _shoot('home-es', (tester) => _start(tester, language: 'es'));
  _shoot('note-reading', (tester) async {
    await _start(tester);
    await tapText(tester, 'Treble clef');
    await tester.ensureVisible(find.text('Start round'));
    await tester.pump();
    await tester.tap(find.text('Start round'));
    await _pass(tester, const Duration(seconds: 1));
    for (var i = 0; i < 6; i++) {
      await _answerNote(tester);
      await _pass(tester, const Duration(seconds: 1));
    }
    await _answerNote(tester);
    await tester.pump(const Duration(milliseconds: 300));
  });
  _shoot('results', (tester) async {
    await _start(tester);
    await tapText(tester, 'Treble clef');
    await tester.ensureVisible(find.text('Start round'));
    await tester.pump();
    await tester.tap(find.text('Start round'));
    await _pass(tester, const Duration(seconds: 1));
    for (var i = 0; i < 18; i++) {
      await _answerNote(tester);
      await _pass(tester, const Duration(seconds: 1));
    }
    await _pass(tester, const Duration(seconds: 62));
    _progress.accept();
    await tester.pumpAndSettle();
  });
  for (final (name, title, user) in [
    ('intervals', 'Intervals', _user),
    ('chords', 'Chords', _allOpen),
  ]) {
    _shoot(name, (tester) async {
      await _start(tester, user: user);
      await tapText(tester, title);
      await tapText(tester, 'Start round');
      await tester.pump(EarRoundFlow.autoPlayDelay);
      await tester.pump();
      await tapFinder(tester, find.byType(AnswerOption).first);
    });
  }
  _shoot('melody-list', (tester) async {
    await _start(tester);
    await tapFinder(tester, find.byType(MelodyCard));
  });
  _shoot('melody', (tester) async {
    await _start(tester);
    await tapFinder(tester, find.byType(MelodyCard));
    await tapText(tester, 'Ode to Joy');
  });
  _shoot('ranking', (tester) async {
    await _start(tester);
    await tapText(tester, 'Ranking');
  });
  _shoot('profile', (tester) async {
    await _start(tester);
    await tapText(tester, 'Profile');
  });
  _shoot('weak-spots', (tester) async {
    await _start(tester);
    await tapText(tester, 'Profile');
    await Scrollable.ensureVisible(
      tester.element(find.text('Weak spots')),
      alignment: 0.05,
    );
    await tester.pumpAndSettle();
  });
}
