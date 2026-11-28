import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:material_ui/material_ui.dart';

/// Standard screen content: safe area, screen margin, limited width and
/// scrolling, so layouts hold at large text sizes.
class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children, this.centered = false});

  final List<Widget> children;

  /// Centers the content vertically when it is shorter than the screen.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Align(
              alignment: centered ? Alignment.center : Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
