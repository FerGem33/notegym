import 'package:final_proyect/app/theme/app_theme.dart';
import 'package:final_proyect/core/widgets/app_text_field.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/state_views.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.dark(),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: Scaffold(body: child),
);

void main() {
  testWidgets('primary button taps only when enabled', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      host(PrimaryButton(label: 'Go', onPressed: () => taps++)),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 1);

    await tester.pumpWidget(
      host(const PrimaryButton(label: 'Go', onPressed: null)),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 1);

    await tester.pumpWidget(
      host(
        PrimaryButton(label: 'Go', onPressed: () => taps++, isLoading: true),
      ),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Go, Loading')), findsOneWidget);
  });

  testWidgets('text field shows its label and error', (tester) async {
    await tester.pumpWidget(
      host(const AppTextField(label: 'Email', errorText: 'Required')),
    );

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Email')), findsOneWidget);
  });

  testWidgets('error view retries, empty and loading views render', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      host(
        ErrorView(title: 'Oops', message: 'Failed', onRetry: () => retries++),
      ),
    );
    await tester.tap(find.text('Try again'));
    expect(retries, 1);

    await tester.pumpWidget(
      host(const EmptyView(title: 'Empty', message: 'Nothing')),
    );
    expect(find.text('Nothing'), findsOneWidget);

    await tester.pumpWidget(host(const LoadingView()));
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });
}
