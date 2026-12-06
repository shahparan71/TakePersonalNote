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

    test('does not parse normal text containing a checklist-looking line', () {
      const description = 'Notes:\n- [ ] markdown example';

      expect(TaskChecklistUtils.parse(description), isNull);
      expect(TaskChecklistUtils.plainText(description), description);
    });

    test('preserves checklist and normal lines in a mixed description', () {
      const items = [
        TaskChecklistItem(
          text: 'Keep this radio',
          isComplete: false,
        ),
        TaskChecklistItem(
          text: 'Regular text\n- [ ] markdown example',
          isComplete: false,
          isChecklist: false,
        ),
        TaskChecklistItem(
          text: 'Completed radio',
          isComplete: true,
        ),
      ];

      final serialized = TaskChecklistUtils.serialize(items);

      expect(
        serialized,
        '<!-- take-personal-note-checklist-v1 mode=checklist -->\n'
        '- [ ] Keep this radio\n'
        '- [n] Regular text\n'
        '- [n] - [ ] markdown example\n'
        '- [x] Completed radio',
      );
      final parsed = TaskChecklistUtils.parse(serialized)!;
      expect(
        parsed.map((item) => (item.text, item.isComplete, item.isChecklist)),
        [
          ('Keep this radio', false, true),
          ('Regular text\n- [ ] markdown example', false, false),
          ('Completed radio', true, true),
        ],
      );
      expect(
        TaskChecklistUtils.plainText(serialized),
        'Keep this radio\nRegular text\n- [ ] markdown example\n'
        'Completed radio',
      );
      expect(TaskChecklistUtils.checklistMode(serialized), isTrue);
      expect(
        TaskChecklistUtils.checklistMode(
          TaskChecklistUtils.serialize(items, checklistMode: false),
        ),
        isFalse,
      );
    });
  });
}
