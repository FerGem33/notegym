import 'package:material_ui/material_ui.dart';

/// A screen's main heading, for screens without an app bar. Screen readers
/// can jump to it.
///
/// It follows the system text size only up to [maxScale]: it's large already,
/// and beyond that long words would break in the middle on narrow phones.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key, this.textAlign});

  final String text;
  final TextAlign? textAlign;

  static const maxScale = 1.4;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxScale,
      child: Text(
        text,
        textAlign: textAlign,
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
  );
}
