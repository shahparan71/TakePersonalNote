class TaskChecklistItem {
  const TaskChecklistItem({
    required this.text,
    required this.isComplete,
    this.isChecklist = true,
  });

  final String text;
  final bool isComplete;
  final bool isChecklist;
}

class TaskChecklistUtils {
  static final RegExp _linePattern = RegExp(r'^- \[([ xX])\] (.*)$');
  static final RegExp _normalLinePattern = RegExp(r'^- \[n\] (.*)$');
  static final RegExp _hybridHeaderPattern = RegExp(
      r'^<!-- take-personal-note-checklist-v1 mode=(checklist|normal) -->$');

  static List<TaskChecklistItem>? parse(String description) {
    if (description.isEmpty) return null;

    final lines = description.replaceAll('\r\n', '\n').split('\n');
    final header = _hybridHeaderPattern.firstMatch(lines.first);
    if (header != null) {
      lines.removeAt(0);
      final items = <TaskChecklistItem>[];
      for (final line in lines) {
        final normalMatch = _normalLinePattern.firstMatch(line);
        if (normalMatch != null) {
          _appendNormalLine(
            items,
            text: normalMatch.group(1)!,
          );
        } else {
          final checklistMatch = _linePattern.firstMatch(line);
          if (checklistMatch == null) {
            _appendNormalLine(items, text: line);
          } else {
            items.add(
              TaskChecklistItem(
                text: checklistMatch.group(2)!,
                isComplete: checklistMatch.group(1)!.toLowerCase() == 'x',
              ),
            );
          }
        }
      }
      return items;
    }

    final items = <TaskChecklistItem>[];
    for (final line in lines) {
      final match = _linePattern.firstMatch(line);
      if (match == null) return null;
      items.add(
        TaskChecklistItem(
          text: match.group(2)!,
          isComplete: match.group(1)!.toLowerCase() == 'x',
        ),
      );
    }
    return items;
  }

  static void _appendNormalLine(
    List<TaskChecklistItem> items, {
    required String text,
  }) {
    if (items.isNotEmpty && !items.last.isChecklist) {
      final previous = items.removeLast();
      items.add(
        TaskChecklistItem(
          text: '${previous.text}\n$text',
          isComplete: false,
          isChecklist: false,
        ),
      );
    } else {
      items.add(
        TaskChecklistItem(
          text: text,
          isComplete: false,
          isChecklist: false,
        ),
      );
    }
  }

  static String serialize(
    Iterable<TaskChecklistItem> items, {
    bool checklistMode = true,
  }) {
    final itemList = items.toList();
    if (itemList.every((item) => item.isChecklist)) {
      return itemList
          .map((item) => '- [${item.isComplete ? 'x' : ' '}] ${item.text}')
          .join('\n');
    }

    final mode = checklistMode ? 'checklist' : 'normal';
    final serializedItems = itemList.expand((item) {
      if (item.isChecklist) {
        return ['- [${item.isComplete ? 'x' : ' '}] ${item.text}'];
      }
      return item.text.split('\n').map((line) => '- [n] $line');
    });
    return '<!-- take-personal-note-checklist-v1 mode=$mode -->\n'
        '${serializedItems.join('\n')}';
  }

  static bool checklistMode(String description) {
    if (description.isEmpty) return false;
    final firstLine = description.replaceAll('\r\n', '\n').split('\n').first;
    final header = _hybridHeaderPattern.firstMatch(firstLine);
    if (header != null) return header.group(1) == 'checklist';
    return parse(description)?.last.isChecklist ?? false;
  }

  static String plainText(String description) {
    final items = parse(description);
    return items == null
        ? description
        : items.map((item) => item.text).join('\n');
  }
}
