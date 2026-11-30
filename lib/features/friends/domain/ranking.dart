/// A row of the weekly ranking.
class RankingEntry {
  const RankingEntry({
    required this.uid,
    required this.name,
    required this.weeklyXp,
    this.isMe = false,
    this.isLoading = false,
    this.rank,
  });

  final String uid;
  final String name;

  /// XP earned this week. Null while loading or if it can't be read.
  final int? weeklyXp;
  final bool isMe;
  final bool isLoading;

  /// Position, starting at 1. Equal XP shares it. Null without [weeklyXp].
  final int? rank;

  RankingEntry _ranked(int rank) => RankingEntry(
    uid: uid,
    name: name,
    weeklyXp: weeklyXp,
    isMe: isMe,
    isLoading: isLoading,
    rank: rank,
  );
}

/// Most XP first; ties by name. Rows without XP go last, without a position.
/// After a tie the next position is skipped: 1, 1, 3.
List<RankingEntry> rankEntries(Iterable<RankingEntry> entries) {
  int byName(RankingEntry a, RankingEntry b) {
    final result = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return result != 0 ? result : a.uid.compareTo(b.uid);
  }

  final known = entries.where((entry) => entry.weeklyXp != null).toList()
    ..sort((a, b) {
      final byXp = b.weeklyXp!.compareTo(a.weeklyXp!);
      return byXp != 0 ? byXp : byName(a, b);
    });
  final ranked = <RankingEntry>[];
  for (var i = 0; i < known.length; i++) {
    final tied = i > 0 && known[i].weeklyXp == known[i - 1].weeklyXp;
    ranked.add(known[i]._ranked(tied ? ranked.last.rank! : i + 1));
  }
  return ranked..addAll(
    entries.where((entry) => entry.weeklyXp == null).toList()..sort(byName),
  );
}
