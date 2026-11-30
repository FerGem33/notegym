import 'package:flutter/services.dart' show FontLoader, rootBundle;

/// Loads the bundled fonts so text is measured as on the phone.
Future<void> loadAppFonts() async {
  final music = FontLoader('Bravura')
    ..addFont(rootBundle.load('assets/fonts/Bravura.otf'));
  await music.load();
  final loader = FontLoader('Inter');
  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  await loader.load();
}
