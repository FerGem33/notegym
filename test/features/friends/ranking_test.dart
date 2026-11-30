import 'package:final_proyect/features/friends/domain/ranking.dart';
import 'package:flutter_test/flutter_test.dart';

RankingEntry _entry(String name, int? xp, {String? uid}) =>
    RankingEntry(uid: uid ?? name, name: name, weeklyXp: xp);

List<String> _rows(List<RankingEntry> entries) => [
  for (final entry in entries) '${entry.rank} ${entry.name} ${entry.weeklyXp}',
];

void main() {
  test('most XP first', () {
    expect(
      _rows(rankEntries([_entry('A', 5), _entry('B', 90), _entry('C', 20)])),
      ['1 B 90', '2 C 20', '3 A 5'],
    );
  });

  test('ties share a position, ordered by name, and skip the next', () {
    expect(
      _rows(
        rankEntries([
          _entry('zoe', 10),
          _entry('Bea', 10),
          _entry('Top', 50),
          _entry('Low', 0),
        ]),
      ),
      ['1 Top 50', '2 Bea 10', '2 zoe 10', '4 Low 0'],
    );
  });

  test('equal names are ordered by ID, so the order never jumps', () {
    final first = _entry('Ana', 1, uid: 'a');
    final second = _entry('Ana', 1, uid: 'b');
    for (final input in [
      [first, second],
      [second, first],
    ]) {
      expect(rankEntries(input).map((entry) => entry.uid), ['a', 'b']);
    }
  });

  test('rows without XP go last, without a position', () {
    expect(
      _rows(
        rankEntries([_entry('Yan', null), _entry('Bo', 0), _entry('Al', null)]),
      ),
      ['1 Bo 0', 'null Al null', 'null Yan null'],
    );
  });
}
