import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// License files of the bundled fonts and sounds, shown with the packages'
/// licenses. The piano samples' license requires visible credit.
const _assetLicenses = {
  'Inter (font)': ['assets/fonts/Inter-LICENSE.txt'],
  'Bravura (music font)': ['assets/fonts/Bravura-LICENSE.txt'],
  'Salamander Grand Piano (piano samples)': [
    'assets/audio/piano/CREDITS.md',
    'assets/audio/piano/LICENSE.txt',
  ],
};

Stream<LicenseEntry> assetLicenses() async* {
  for (final MapEntry(key: name, value: files) in _assetLicenses.entries) {
    final texts = [for (final file in files) await rootBundle.loadString(file)];
    yield LicenseEntryWithLineBreaks([name], texts.join('\n\n'));
  }
}

void registerAssetLicenses() => LicenseRegistry.addLicense(assetLicenses);
