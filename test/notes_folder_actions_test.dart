import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:take_personal_note/l10n/app_localizations.dart';
import 'package:take_personal_note/models/note.dart';
import 'package:take_personal_note/screens/notes_screen.dart';
import 'package:take_personal_note/services/folder_provider.dart';
import 'package:take_personal_note/services/google_drive_sync_service.dart';
import 'package:take_personal_note/services/note_provider.dart';
import 'package:take_personal_note/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('saves a folder name without stacking modal routes',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    SharedPreferences.setMockInitialValues({
      'note_folders': ['Work'],
    });
    final folderProvider = FolderProvider();
    await folderProvider.loadFolders();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<FolderProvider>.value(value: folderProvider),
          ChangeNotifierProvider<NoteProvider>.value(
              value: _FakeNoteProvider()),
          ChangeNotifierProvider<GoogleDriveSyncService>.value(
              value: GoogleDriveSyncService()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          home: const NotesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Work'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit folder'));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(TextField).last).bottom,
        lessThanOrEqualTo(500));

    await tester.enterText(find.byType(TextField).last, 'Projects');
    await tester.tap(find.widgetWithText(TextButton, 'Save'));
    await tester.pumpAndSettle();

    expect(folderProvider.folders, ['Projects']);
    expect(tester.takeException(), isNull);
  });
}

class _FakeNoteProvider extends NoteProvider {
  @override
  Future<void> renameCategoryInNotes(
      String oldCategory, String newCategory) async {}

  @override
  Future<void> fetchNotes(
      {String? query, String? category, int? color, String? orderBy}) async {}

  @override
  List<MyNote> get notes => [];

  @override
  List<MyNote> get hiddenNotes => [];
}
