# test/ — Test Suite

Unit, widget, and utility tests for Take Personal Note.

| Folder or file | What lives there | Read before changing |
|---|---|---|
| `drive_sync_banner_test.dart` | Tests for Google Drive backup sync banner display conditions | [drive_sync_utils.dart](../lib/utils/drive_sync_utils.dart) |
| `widget_test.dart` | Smoke test placeholder for widget tree | [lib/main.dart](../lib/main.dart) |
| `folder_provider_test.dart` | Tests folder renaming and duplicate-name validation | [folder_provider.dart](../lib/services/folder_provider.dart) |
| `notes_folder_actions_test.dart` | Tests folder edit flow stays in one modal route | [notes_screen.dart](../lib/screens/notes_screen.dart) |
| `backup_service_test.dart` | Tests backup folder extraction and task checklist persistence | [backup_service.dart](../lib/services/backup_service.dart) |
| `task_checklist_utils_test.dart` | Tests task checklist encoding and plain-text display | [task_checklist_utils.dart](../lib/utils/task_checklist_utils.dart) |
| `task_edit_checklist_test.dart` | Tests explicit checklist lines, wrapping, and completion ordering | [task_edit_screen.dart](../lib/screens/task_edit_screen.dart) |
| `trash_screen_test.dart` | Tests trash fallback titles, snippets, preview sheet, restore, and clear all | [trash_screen.dart](../lib/screens/trash_screen.dart) |

### Test rules
- Run tests via `fvm flutter test`.
- New business logic and utility functions must be accompanied by unit tests.
- Mock platform channels (notifications, SQLite, secure storage) when writing widget tests.
