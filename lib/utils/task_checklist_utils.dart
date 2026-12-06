class TaskChecklistItem {
  const TaskChecklistItem({required this.text, required this.isComplete});

  final String text;
  final bool isComplete;
}

class TaskChecklistUtils {
  static final RegExp _linePattern = RegExp(r'^- \[([ xX])\] (.*)$');

  static List<TaskChecklistItem>? parse(String description) {
    if (description.isEmpty) return null;

    final lines = description.replaceAll('\r\n', '\n').split('\n');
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

  static String serialize(Iterable<TaskChecklistItem> items) {
    return items
        .map((item) => '- [${item.isComplete ? 'x' : ' '}] ${item.text}')
        .join('\n');
  }

  static String plainText(String description) {
    final items = parse(description);
    return items == null
        ? description
        : items.map((item) => item.text).join('\n');
  }
}
