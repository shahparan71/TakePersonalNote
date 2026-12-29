import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:take_personal_note/services/folder_provider.dart';
import 'package:take_personal_note/services/google_drive_sync_service.dart';
import 'package:take_personal_note/services/note_provider.dart';
import 'package:take_personal_note/services/task_provider.dart';
import 'package:take_personal_note/widgets/app_snack_bar.dart';


bool shouldShowLocalBackupBanner({
  required int noteCount,
  required int taskCount,
  required bool notesPendingSync,
  required bool tasksPendingSync,
}) {
  return (noteCount > 0 || taskCount > 0) && (notesPendingSync || tasksPendingSync);
}

Future<void> applyDriveSyncResult(BuildContext context, GoogleDriveSyncResult result) async {
  if (!result.success) return;
  await Provider.of<NoteProvider>(context, listen: false).refreshAll();
  if (!context.mounted) return;
  await Provider.of<TaskProvider>(context, listen: false).refreshAll();
  if (!context.mounted) return;
  for (final folder in result.folders) {
    await Provider.of<FolderProvider>(context, listen: false).addFolder(folder);
    if (!context.mounted) return;
  }
}

void showDriveSyncSnackBar(BuildContext context, GoogleDriveSyncResult result) {
  AppSnackBar.show(
    context,
    message: result.message,
    type: result.success ? AppSnackBarType.success : AppSnackBarType.error,
  );
}

Future<void> confirmFetchFromDrive(BuildContext context, {required VoidCallback onConfirm}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Fetch from Drive?'),
      content: const Text(
        'Notes and tasks from your Google Drive backup will be merged with your existing data.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            Navigator.pop(ctx);
            onConfirm();
          },
          child: const Text('Continue'),
        ),
      ],
    ),
  );
}
