import 'package:material_ui/material_ui.dart';

/// The NoteGym mark. Decorative: the app name is always written next to it.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  /// Built by tool/app_icon/generate.py.
  static const asset = 'assets/brand/logo.png';

  final double size;

  @override
  Widget build(BuildContext context) =>
      Image.asset(asset, width: size, height: size, excludeFromSemantics: true);
}
