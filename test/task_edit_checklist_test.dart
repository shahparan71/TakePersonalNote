import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:take_personal_note/l10n/app_localizations.dart';
import 'package:take_personal_note/screens/task_edit_screen.dart';
import 'package:take_personal_note/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('manual line breaks add items and completed items move to bottom',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme,
        home: const TaskEditScreen(
          initialText:
              'A long first line that wraps on the screen without creating another item\nSecond line',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Checklist mode'));
    await tester.pumpAndSettle();

    final firstLine = find.byKey(const ValueKey<int>(0));
    final secondLine = find.byKey(const ValueKey<int>(1));
    expect(firstLine, findsOneWidget);
    expect(secondLine, findsOneWidget);

    await tester.enterText(secondLine, 'Second line');
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(secondLine).controller!.text, 'Second lin');

    await tester.tap(find.byTooltip('Done').first);
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(firstLine).dy,
        greaterThan(tester.getTopLeft(secondLine).dy));
    expect(
      tester.widget<TextField>(firstLine).style!.decoration,
      TextDecoration.lineThrough,
    );

    await tester.tap(secondLine);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<int>(2)), findsOneWidget);
    expect(find.byKey(const ValueKey<int>(0)), findsOneWidget);
    expect(find.byKey(const ValueKey<int>(1)), findsOneWidget);

    await tester.tap(find.byTooltip('Checklist mode'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<int>(0)), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });
}
