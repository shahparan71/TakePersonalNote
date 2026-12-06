import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:take_personal_note/models/task.dart';
import 'package:take_personal_note/services/backup_service.dart';
import 'package:take_personal_note/utils/task_checklist_utils.dart';

void main() {
  group('BackupService.foldersFromBackup', () {
    test('includes note categories when folder metadata is missing', () {
      final folders = BackupService.foldersFromBackup({
        'notes': [
          {'category': 'ind'},
          {'category': 'abc'},
          {'category': null},
          {'category': '  '},
        ],
      });

      expect(folders, ['ind', 'abc']);
    });

    test('combines explicit folders and note categories without duplicates',
        () {
      final folders = BackupService.foldersFromBackup({
        'folders': ['ind', ' work '],
        'notes': [
          {'category': 'ind'},
          {'category': 'personal'},
        ],
      });

      expect(folders, ['ind', 'work', 'personal']);
    });
  });

  test('preserves task checklist state through backup JSON', () {
    final description = TaskChecklistUtils.serialize(
      const [
        TaskChecklistItem(text: 'Pending item', isComplete: false),
        TaskChecklistItem(
          text: 'Normal text',
          isComplete: false,
          isChecklist: false,
        ),
        TaskChecklistItem(text: 'Completed item', isComplete: true),
      ],
      checklistMode: false,
    );
    final task = Task(
      title: 'Checklist',
      description: description,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );

    final backupJson = BackupService().encodeBackup([], [task]);
    final backup = jsonDecode(backupJson) as Map<String, dynamic>;
    final taskMap =
        (backup['tasks'] as List<dynamic>).single as Map<String, dynamic>;
    final restoredTask = Task.fromMap(taskMap);

    expect(restoredTask.description, description);
    expect(
      TaskChecklistUtils.parse(restoredTask.description)!.map(
        (item) => (item.text, item.isComplete, item.isChecklist),
      ),
      [
        ('Pending item', false, true),
        ('Normal text', false, false),
        ('Completed item', true, true),
      ],
    );
    expect(TaskChecklistUtils.checklistMode(restoredTask.description), isFalse);
  });
}
