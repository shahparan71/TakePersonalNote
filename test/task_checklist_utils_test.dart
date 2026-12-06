import 'package:flutter_test/flutter_test.dart';
import 'package:take_personal_note/utils/task_checklist_utils.dart';

void main() {
  group('TaskChecklistUtils', () {
    test('round trips checklist text and completion state', () {
      const items = [
        TaskChecklistItem(text: 'First item', isComplete: false),
        TaskChecklistItem(text: 'Finished item', isComplete: true),
        TaskChecklistItem(text: '', isComplete: false),
      ];

      final serialized = TaskChecklistUtils.serialize(items);

      expect(
        serialized,
        '- [ ] First item\n- [x] Finished item\n- [ ] ',
      );
      final parsed = TaskChecklistUtils.parse(serialized)!;
      expect(
        parsed.map((item) => (item.text, item.isComplete)),
        [
          ('First item', false),
          ('Finished item', true),
          ('', false),
        ],
      );
      expect(TaskChecklistUtils.plainText(serialized),
          'First item\nFinished item\n');
    });

    test('leaves ordinary multiline descriptions unchanged', () {
      const description = 'A regular description\nwith multiple lines';

      expect(TaskChecklistUtils.parse(description), isNull);
      expect(TaskChecklistUtils.plainText(description), description);
    });
  });
}
