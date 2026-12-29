// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get archive => 'Archive';

  @override
  String get noArchivedNotes => 'No archived notes';

  @override
  String get archiveInstruction =>
      'Long-press a note and archive it from Notes';

  @override
  String get untitled => 'Untitled';

  @override
  String get restore => 'Restore';

  @override
  String get calendar => 'Calendar';

  @override
  String get noTasksForThisDay => 'No tasks for this day';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get goodMorning => 'Good Morning';

  @override
  String get goodAfternoon => 'Good Afternoon';

  @override
  String get goodEvening => 'Good Evening';

  @override
  String get takeNotes => 'Take Notes';

  @override
  String get overview => 'Overview';

  @override
  String get notesTitle => 'Notes';

  @override
  String get pending => 'Pending';

  @override
  String get pinned => 'Pinned';

  @override
  String get done => 'Done';

  @override
  String get upcomingTasks => 'Upcoming Tasks';

  @override
  String get seeAll => 'See all';

  @override
  String get noNotesOrTasksYet => 'No notes or tasks yet';

  @override
  String get emptyWorkspaceRestore =>
      'Your workspace is empty. Restore a previous backup from Google Drive to get your notes back.';

  @override
  String get fetching => 'Fetching...';

  @override
  String get fetchFromGoogleDrive => 'Fetch from Google Drive';

  @override
  String get driveSyncActive => 'Drive Sync Active';

  @override
  String get driveSyncActiveDesc =>
      'You are logged in. All data is automatically synced to Google Drive in real-time.';

  @override
  String get localDataReady => 'Sync data with Google Drive';

  @override
  String get saveLocalNotesDesc =>
      'Connect to Google Drive to merge your local notes and tasks with your cloud backup so no data is lost.';

  @override
  String get uploading => 'Syncing...';

  @override
  String get saveToGoogleDrive => 'Sync with Google Drive';

  @override
  String get noUpcomingReminders => 'No upcoming reminders';

  @override
  String get hiddenNotes => 'Hidden Notes';

  @override
  String get noHiddenNotes => 'No hidden notes';

  @override
  String get hiddenNotesDesc =>
      'Notes you hide from the main list appear here. They are not deleted.';

  @override
  String get unhide => 'Unhide';

  @override
  String get appLocked => 'App Locked';

  @override
  String get pleaseAuthenticateToContinue => 'Please authenticate to continue';

  @override
  String get unlock => 'Unlock';

  @override
  String get addTitle => 'Add Title';

  @override
  String get startTypingNote => 'Start typing your note here...';

  @override
  String get noteReminder => 'Note Reminder';

  @override
  String get expired => 'Expired';

  @override
  String get repeat => 'Repeat';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get custom => 'Custom';

  @override
  String get none => 'None';

  @override
  String get searchNotes => 'Search notes...';

  @override
  String get noNotesYet => 'No notes yet. Add one!';

  @override
  String get noNotesInFolder => 'No notes in this folder';

  @override
  String get hiddenNotesTooltip => 'Hidden notes';

  @override
  String get cardViewTooltip => 'Card view';

  @override
  String get listViewTooltip => 'List view';

  @override
  String get sortTooltip => 'Sort';

  @override
  String get all => 'All';

  @override
  String get folder => 'Folder';

  @override
  String get noFolder => 'No folder';

  @override
  String get addFolder => 'Add folder';

  @override
  String get newFolder => 'New';

  @override
  String get newFolderTitle => 'New Folder';

  @override
  String get folderNameHint => 'Folder name';

  @override
  String get editFolder => 'Edit folder';

  @override
  String get editFolderTitle => 'Edit Folder';

  @override
  String get deleteFolder => 'Delete folder';

  @override
  String get deleteFolderTitle => 'Delete Folder?';

  @override
  String deleteFolderConfirmation(String folderName) {
    return 'Delete \"$folderName\"? Notes in this folder will move to All.';
  }

  @override
  String get folderAlreadyExists => 'A folder with that name already exists.';

  @override
  String get folderUpdateFailed =>
      'Could not update the folder. Please try again.';

  @override
  String get folderCreated => 'Folder created';

  @override
  String get folderDeleted => 'Folder deleted';

  @override
  String get checklistMode => 'Checklist mode';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get moveToFolder => 'Move to folder';

  @override
  String get removeFromFolder => 'Remove from folder';

  @override
  String get deleteNotesTitle => 'Delete notes?';

  @override
  String get sortByDate => 'Sort by Date';

  @override
  String get sortByTitle => 'Sort by Title';

  @override
  String get sortByColor => 'Sort by Color';

  @override
  String get move => 'Move';

  @override
  String get pin => 'Pin';

  @override
  String get hide => 'Hide';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get settings => 'Settings';

  @override
  String get general => 'General';

  @override
  String get appLanguage => 'App Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeMode => 'Theme Mode';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App Lock';

  @override
  String get appLockDesc => 'Require authentication to open app';

  @override
  String get batteryOptimization => 'Battery Optimization';

  @override
  String get batteryOptimizationDesc => 'Disable to ensure reliable reminders';

  @override
  String get storageBackup => 'Storage & Backup';

  @override
  String get syncDrive => 'Sync with Google Drive Backup';

  @override
  String get working => 'Working...';

  @override
  String get tapToBackup => 'Tap to backup or restore';

  @override
  String get autoSyncDrive => 'Auto-sync to Google Drive';

  @override
  String get autoSyncDriveDesc =>
      'Automatically backs up notes and tasks when the app opens or resumes (requires sign-in)';

  @override
  String get exportData => 'Export Data';

  @override
  String get googleDriveBackup => 'Google Drive Backup';

  @override
  String get syncToDrive => 'Sync to Drive';

  @override
  String get signOut => 'Sign out';

  @override
  String get chooseExportFormat => 'Choose your preferred export format:';

  @override
  String get tasks => 'Tasks';

  @override
  String get searchTasks => 'Search tasks...';

  @override
  String get deleteSelected => 'Delete selected';

  @override
  String get filter => 'Filter';

  @override
  String get noTasksYet => 'No tasks yet';

  @override
  String get completed => 'Completed';

  @override
  String get filterByPriority => 'Filter by Priority';

  @override
  String get filterByStatus => 'Filter by Status';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get deleteTask => 'Delete Task';

  @override
  String get newTask => 'New Task';

  @override
  String get editTask => 'Edit Task';

  @override
  String get whatNeedsToBeDone => 'What needs to be done?';

  @override
  String get reliableReminders => 'Reliable Reminders';

  @override
  String get reliableRemindersDesc =>
      'To ensure your task reminders fire on time even when the app is closed, please disable battery optimization for this app in your device settings.';

  @override
  String get later => 'LATER';

  @override
  String get openSettings => 'SETTINGS';

  @override
  String get taskReminder => 'Task Reminder';

  @override
  String get customRepeat => 'Custom Repeat';

  @override
  String get every => 'Every ';

  @override
  String get days => 'Days';

  @override
  String get weeks => 'Weeks';

  @override
  String get months => 'Months';

  @override
  String get trash => 'Trash';

  @override
  String get trashIsEmpty => 'Trash is empty';

  @override
  String get trashIsEmptyDesc =>
      'Deleted notes appear here so you can restore or permanently remove them.';

  @override
  String get trashAutoDeleteNotice =>
      'Notes in trash are permanently removed after 30 days. Tap a note to preview.';

  @override
  String trashItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in trash',
      one: '1 item in trash',
    );
    return '$_temp0';
  }

  @override
  String get clearAll => 'Clear all';

  @override
  String get emptyTrashTitle => 'Empty trash?';

  @override
  String emptyTrashConfirmation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return 'Permanently delete $_temp0? This action cannot be undone.';
  }

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleteForeverTitle => 'Delete permanently?';

  @override
  String get deleteForeverConfirmation =>
      'This note will be permanently deleted and cannot be restored.';

  @override
  String get noteRestored => 'Note restored';

  @override
  String get trashCleared => 'Trash cleared';

  @override
  String get trashClearedAndSynced =>
      'Trash cleared and Google Drive backup updated';

  @override
  String get trashClearedDriveSyncFailed =>
      'Trash cleared locally. Could not update Google Drive backup.';

  @override
  String get emptyNotePreview => 'No content';

  @override
  String deletedLabel(String date) {
    return 'Deleted $date';
  }

  @override
  String get newShareReceived => 'New Share Received';

  @override
  String get saveTextAsNoteOrTask =>
      'Would you like to save this text as a Note or a Task?';

  @override
  String get asNote => 'AS NOTE';

  @override
  String get asTask => 'AS TASK';

  @override
  String get supportSection => 'Support';

  @override
  String get supportMyWork => 'Support my work';

  @override
  String get supportMyWorkDesc => 'Buy me a coffee to support future updates';

  @override
  String get supportLinkNotConfigured => 'Support link is not configured yet.';

  @override
  String get supportLinkOpenFailed =>
      'Could not open the support page. Please try again.';

  @override
  String get noteAdded => 'Note added';

  @override
  String get noteUpdated => 'Note updated';

  @override
  String get notesUpdated => 'Notes updated';

  @override
  String get taskAdded => 'Task added';

  @override
  String get taskUpdated => 'Task updated';

  @override
  String get noteDeleted => 'Note deleted';

  @override
  String get notesDeleted => 'Notes deleted';

  @override
  String get taskDeleted => 'Task deleted';

  @override
  String get tasksDeleted => 'Tasks deleted';
}
