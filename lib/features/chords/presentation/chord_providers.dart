import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Replaceable with a seeded generator in tests.
final chordRandomProvider = Provider<Random>((ref) => Random());
