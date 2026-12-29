import 'package:take_personal_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:take_personal_note/models/recurring_interval.dart';
import '../models/task.dart';
import '../services/task_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/design_widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/date_utils.dart';
import '../utils/url_utils.dart';
import '../utils/task_checklist_utils.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Extracts the first URL that overlaps with the current text [selection] in [text].
String? _urlInSelection(String text, TextSelection selection) {
  if (selection.isCollapsed) return null;
  final urlRegex = RegExp(r'(https?://[^\s]+)|(www\.[^\s]+)', caseSensitive: false);
  for (final match in urlRegex.allMatches(text)) {
    // Check overlap
    if (match.start < selection.end && match.end > selection.start) {
      return match.group(0);
    }
  }
  return null;
}

// ---------------------------------------------------------------------------
// Widget
// ---------------------------------------------------------------------------

class TaskEditScreen extends StatefulWidget {
  final Task? task;
  final String? initialText;
  const TaskEditScreen({super.key, this.task, this.initialText});

  @override
  State<TaskEditScreen> createState() => _TaskEditScreenState();
}

class _TaskChecklistLine {
  _TaskChecklistLine({
    required this.id,
    required String text,
    required this.isComplete,
    required this.isChecklist,
  }) : controller = TextEditingController(text: text);

  final int id;
  final TextEditingController controller;
  final FocusNode focusNode = FocusNode();
  bool isComplete;
  bool isChecklist;

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}

class _TaskEditScreenState extends State<TaskEditScreen> {
  late TextEditingController _descController;
  final FocusNode _descFocusNode = FocusNode();
  final List<_TaskChecklistLine> _checklistLines = [];
  int _nextChecklistLineId = 0;
  bool _isChecklistMode = false;
  DateTime? _reminderTime;
  bool _isRecurring = false;
  RecurringInterval _recurringInterval = RecurringInterval.none;
  int? _customIntervalValue;
  CustomIntervalUnit? _customIntervalUnit;
  bool _isSaving = false;
  late final String _initialDescription;
  late final DateTime? _initialReminderTime;
  late final bool _initialIsRecurring;
  late final RecurringInterval _initialRecurringInterval;
  late final int? _initialCustomIntervalValue;
  late final CustomIntervalUnit? _initialCustomIntervalUnit;

  /// The URL currently detected in the text selection (null = none).
  String? _selectedUrl;

  @override
  void initState() {
    super.initState();
    final initialDescription =
        widget.task?.description ?? widget.initialText ?? '';
    final savedChecklist = TaskChecklistUtils.parse(initialDescription);
    _isChecklistMode = TaskChecklistUtils.checklistMode(initialDescription);
    _descController = TextEditingController(
      text: savedChecklist == null ? initialDescription : '',
    );
    if (savedChecklist != null) {
      _checklistLines.addAll(
        savedChecklist.map(
          (item) => _createChecklistLine(
            text: item.text,
            isComplete: item.isComplete,
            isChecklist: item.isChecklist,
          ),
        ),
      );
    }
    _reminderTime = widget.task?.reminderTime;
    _isRecurring = widget.task?.isRecurring ?? false;
    _recurringInterval =
        widget.task?.recurringInterval ?? RecurringInterval.none;
    _customIntervalValue = widget.task?.customIntervalValue;
    _customIntervalUnit = widget.task?.customIntervalUnit;
    if (_isRecurring && _recurringInterval == RecurringInterval.none) {
      _recurringInterval = RecurringInterval.daily;
    }
    _initialDescription = initialDescription;
    _initialReminderTime = _reminderTime;
    _initialIsRecurring = _isRecurring;
    _initialRecurringInterval = _recurringInterval;
    _initialCustomIntervalValue = _customIntervalValue;
    _initialCustomIntervalUnit = _customIntervalUnit;

    _descController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _descController.removeListener(_onTextChanged);
    _descController.dispose();
    _descFocusNode.dispose();
    for (final line in _checklistLines) {
      line.dispose();
    }
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // URL detection
  // -------------------------------------------------------------------------

  void _onTextChanged() {
    _checkUrlInSelection();
  }

  void _checkUrlInSelection() {
    _checkUrlInController(_descController);
  }

  void _checkUrlInController(TextEditingController controller) {
    final sel = controller.selection;
    final url = _urlInSelection(controller.text, sel);
    if (url != _selectedUrl) {
      setState(() => _selectedUrl = url);
    }
  }

  _TaskChecklistLine _createChecklistLine({
    String text = '',
    bool isComplete = false,
    bool isChecklist = true,
  }) {
    return _TaskChecklistLine(
      id: _nextChecklistLineId++,
      text: text,
      isComplete: isComplete,
      isChecklist: isChecklist,
    );
  }

  String get _plainDescription => _checklistLines.isNotEmpty
      ? _checklistLines.map((line) => line.controller.text).join('\n')
      : _descController.text;

  String get _descriptionToSave => _checklistLines.isNotEmpty
      ? TaskChecklistUtils.serialize(
          _checklistLines.map(
            (line) => TaskChecklistItem(
              text: line.controller.text,
              isComplete: line.isComplete,
              isChecklist: line.isChecklist,
            ),
          ),
          checklistMode: _isChecklistMode,
        )
      : _descController.text;

  void _toggleChecklistMode() {
    if (_isChecklistMode) {
      _TaskChecklistLine? lineToFocus;
      setState(() {
        _isChecklistMode = false;
        _selectedUrl = null;
        if (_checklistLines.isNotEmpty) {
          lineToFocus = _findOrAddInputLine(isChecklist: false);
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (lineToFocus != null) {
          lineToFocus!.focusNode.requestFocus();
        } else {
          _descFocusNode.requestFocus();
        }
      });
      return;
    }

    final oldLines = List<_TaskChecklistLine>.from(_checklistLines);
    final convertExistingLines = _checklistLines.isEmpty ||
        !_checklistLines.any((line) => line.isChecklist);
    _TaskChecklistLine? lineToFocus;
    final convertedTexts = convertExistingLines
        ? _checklistLines.isEmpty
            ? _descController.text.replaceAll('\r\n', '\n').split('\n')
            : _checklistLines.map((line) => line.controller.text).toList()
        : null;
    if (convertExistingLines) _descController.clear();
    setState(() {
      if (convertExistingLines) {
        _checklistLines
          ..clear()
          ..addAll(
              convertedTexts!.map((text) => _createChecklistLine(text: text)));
      } else {
        lineToFocus = _findOrAddInputLine(isChecklist: true);
      }
      _isChecklistMode = true;
      _selectedUrl = null;
    });
    _descFocusNode.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final line in oldLines) {
        if (!_checklistLines.contains(line)) line.dispose();
      }
      if (!mounted || _checklistLines.isEmpty) return;
      (lineToFocus ?? _checklistLines.first).focusNode.requestFocus();
    });
  }

  _TaskChecklistLine _findOrAddInputLine({required bool isChecklist}) {
    if (_checklistLines.isNotEmpty &&
        _checklistLines.last.isChecklist == isChecklist &&
        !_checklistLines.last.isComplete &&
        _checklistLines.last.controller.text.isEmpty) {
      return _checklistLines.last;
    }

    final line = _createChecklistLine(isChecklist: isChecklist);
    var insertIndex = _checklistLines.length;
    final firstCompletedIndex =
        _checklistLines.indexWhere((item) => item.isComplete);
    if (firstCompletedIndex >= 0) insertIndex = firstCompletedIndex;
    _checklistLines.insert(insertIndex, line);
    return line;
  }

  void _addChecklistLine(int afterIndex) {
    final line = _createChecklistLine(isChecklist: _isChecklistMode);
    setState(() {
      var insertIndex = afterIndex + 1;
      final firstCompletedIndex =
          _checklistLines.indexWhere((item) => item.isComplete);
      if (firstCompletedIndex >= 0 && insertIndex > firstCompletedIndex) {
        insertIndex = firstCompletedIndex;
      }
      _checklistLines.insert(insertIndex, line);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) line.focusNode.requestFocus();
    });
  }

  KeyEventResult _handleChecklistKey(
    _TaskChecklistLine line,
    KeyEvent event,
  ) {
    final selection = line.controller.selection;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        selection.isValid &&
        selection.isCollapsed &&
        selection.baseOffset == 0) {
      if (line.isChecklist) {
        setState(() {
          line.isChecklist = false;
          line.isComplete = false;
        });
        return KeyEventResult.handled;
      }

      if (line.controller.text.isEmpty) {
        final lineIndex = _checklistLines.indexOf(line);
        if (lineIndex < 0) return KeyEventResult.ignored;
        final focusIndex = lineIndex > 0
            ? lineIndex - 1
            : _checklistLines.length > 1
                ? 1
                : -1;
        final focusLine =
            focusIndex >= 0 ? _checklistLines[focusIndex] : null;

        setState(() {
          _checklistLines.removeAt(lineIndex);
          if (_checklistLines.isEmpty) _isChecklistMode = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          line.dispose();
          if (!mounted) return;
          if (focusLine == null) {
            _descFocusNode.requestFocus();
          } else {
            focusLine.controller.selection = TextSelection.collapsed(
              offset: focusLine.controller.text.length,
            );
            focusLine.focusNode.requestFocus();
          }
        });
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _toggleChecklistLine(_TaskChecklistLine line) {
    setState(() {
      line.isComplete = !line.isComplete;
      final pending = _checklistLines.where((item) => !item.isComplete).toList();
      final completed = _checklistLines.where((item) => item.isComplete).toList();
      _checklistLines
        ..clear()
        ..addAll(pending)
        ..addAll(completed);
    });
  }

  void _clearDescription() {
    if (_checklistLines.isEmpty) {
      _descController.clear();
      setState(() => _selectedUrl = null);
      return;
    }

    final oldLines = List<_TaskChecklistLine>.from(_checklistLines);
    if (!_isChecklistMode) {
      _descController.clear();
      setState(() {
        _checklistLines.clear();
        _selectedUrl = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final line in oldLines) {
          line.dispose();
        }
        if (mounted) _descFocusNode.requestFocus();
      });
      return;
    }

    final nextLine = _createChecklistLine(isChecklist: true);
    setState(() {
      _checklistLines
        ..clear()
        ..add(nextLine);
      _selectedUrl = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final line in oldLines) {
        line.dispose();
      }
      if (mounted) nextLine.focusNode.requestFocus();
    });
  }

  // -------------------------------------------------------------------------
  // Battery / notifications
  // -------------------------------------------------------------------------



  Future<void> _scheduleOrCancelNotification(
    int? taskId,
    String title, {
    required ScaffoldMessengerState messenger,
    required AppPalette palette,
    required String baseMessage,
  }) async {
    if (taskId == null) {
      AppSnackBar.showWithMessenger(
        messenger,
        message: baseMessage,
        type: AppSnackBarType.success,
        palette: palette,
      );
      return;
    }
    final notifId = taskId + 10000;
    if (_reminderTime == null) {
      await NotificationService().cancelNotification(notifId);
      AppSnackBar.showWithMessenger(
        messenger,
        message: baseMessage,
        type: AppSnackBarType.success,
        palette: palette,
      );
      return;
    }
    final success =
        await NotificationService().scheduleNotificationWithCustomInterval(
      id: notifId,
      title: AppLocalizations.of(context)!.taskReminder,
      body: title,
      scheduledDate: _reminderTime!,
      payload: 'task_$taskId',
      recurrence:
          _isRecurring ? _recurringInterval : RecurringInterval.none,
      customIntervalValue: _customIntervalValue,
      customIntervalUnit: _customIntervalUnit,
    );
    _showSchedulingFeedback(
      success,
      messenger: messenger,
      palette: palette,
      baseMessage: baseMessage,
    );
  }

  /// Saves the task without navigating away. Returns true if saved.
  Future<bool> _saveTaskOnly() async {
    final descriptionToSave = _descriptionToSave;
    final plainDescription = _plainDescription;
    if (plainDescription.trim().isEmpty) return false;
    if (_isSaving) return false;
    if (widget.task != null && !_hasTaskChanges) return false;
    setState(() => _isSaving = true);

    final provider = Provider.of<TaskProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final palette = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final isNew = widget.task == null;
    final baseMessage = isNew ? l10n.taskAdded : l10n.taskUpdated;
    final now = DateTime.now();

    String generatedTitle = plainDescription.trim();
    if (generatedTitle.contains('\n')) {
      generatedTitle = generatedTitle.split('\n').first;
    }
    if (generatedTitle.length > 50) {
      generatedTitle = '${generatedTitle.substring(0, 47)}...';
    }

    final task = (widget.task ??
            Task(
              title: generatedTitle,
              createdAt: now,
              updatedAt: now,
            ))
        .copyWith(
      title: generatedTitle,
      description: descriptionToSave,
      priority: widget.task?.priority ?? TaskPriority.low,
      reminderTime: _reminderTime,
      isRecurring: _reminderTime == null ? false : _isRecurring,
      recurringInterval: _reminderTime == null
          ? RecurringInterval.none
          : (_isRecurring ? _recurringInterval : RecurringInterval.none),
      customIntervalValue: _customIntervalValue,
      customIntervalUnit: _customIntervalUnit,
      updatedAt: now,
    );

    try {
      if (isNew) {
        final id = await provider.addTask(task);
        await _scheduleOrCancelNotification(
          id,
          generatedTitle,
          messenger: messenger,
          palette: palette,
          baseMessage: baseMessage,
        );
      } else {
        await provider.updateTask(task);
        await _scheduleOrCancelNotification(
          widget.task!.id,
          generatedTitle,
          messenger: messenger,
          palette: palette,
          baseMessage: baseMessage,
        );
      }

      return true;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  bool get _hasTaskChanges =>
      _descriptionToSave != _initialDescription ||
      _reminderTime != _initialReminderTime ||
      _isRecurring != _initialIsRecurring ||
      _recurringInterval != _initialRecurringInterval ||
      _customIntervalValue != _initialCustomIntervalValue ||
      _customIntervalUnit != _initialCustomIntervalUnit;


  void _showSchedulingFeedback(
    bool success, {
    required ScaffoldMessengerState messenger,
    required AppPalette palette,
    required String baseMessage,
  }) {
    String detail;
    if (success) {
      detail =
          'Reminder scheduled for ${DateFormat('MMM d, h:mm a').format(_reminderTime!)}';
      if (_isRecurring &&
          _recurringInterval != RecurringInterval.none) {
        if (_recurringInterval == RecurringInterval.custom) {
          detail +=
              ' (Every $_customIntervalValue ${_customIntervalUnit?.name})';
        } else {
          detail += ' (${_recurringInterval.name})';
        }
      }
    } else if (_reminderTime!.isBefore(DateTime.now()) && !_isRecurring) {
      detail = 'Reminder skipped: time is in the past';
    } else {
      detail = 'Failed to schedule reminder';
    }
    AppSnackBar.showWithMessenger(
      messenger,
      message: '$baseMessage • $detail',
      type: success ? AppSnackBarType.success : AppSnackBarType.warning,
      palette: palette,
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final charCount = _plainDescription.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _saveTaskOnly();
        if (mounted) Navigator.pop(context, result);
      },
      child: Scaffold(
        backgroundColor: colors.scaffoldBg,
        appBar: _buildAppBar(colors),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                children: [
                  if (_reminderTime != null) ...[
                    _buildReminderCard(),
                    const SizedBox(height: 16),
                  ],
                  _buildTextInputCard(colors),
                  const SizedBox(height: 8),
                  // Character counter row
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$charCount characters',
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: colors.textSecondary.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // URL action bar — shown when a URL is selected
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) =>
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                        parent: anim, curve: Curves.easeOutCubic)),
                    child: child,
                  ),
              child: _selectedUrl != null
                  ? _buildUrlActionBar(colors, _selectedUrl!)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(AppPalette colors) {
    return AppBar(
      backgroundColor: colors.scaffoldBg,
      elevation: 0,
      title: Text(
        widget.task == null
            ? AppLocalizations.of(context)!.newTask
            : AppLocalizations.of(context)!.editTask,
        style: GoogleFonts.outfit(
            fontWeight: FontWeight.w600, color: colors.textPrimary),
      ),
      actions: [
        // Reminder toggle
        IconButton(
          tooltip: _reminderTime == null ? 'Set reminder' : 'Clear reminder',
          icon: Icon(
            _reminderTime == null
                ? Icons.notifications_none_outlined
                : Icons.notifications_active,
            color: _reminderTime == null
                ? colors.textSecondary
                : colors.fabDark,
          ),
          onPressed: () {
            if (_reminderTime == null) {
              _selectReminder(context);
            } else {
              setState(() {
                _reminderTime = null;
                _isRecurring = false;
                _recurringInterval = RecurringInterval.none;
              });
            }
          },
        ),
        // Save button
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _isSaving
              ? Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: AppColors.actionSave),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white)),
                  ),
                )
              : CircleActionButton(
                  icon: Icons.check,
                  color: AppColors.actionSave,
                  size: 40,
                  onPressed: () => Navigator.maybePop(context),
                ),
        ),
      ],
    );
  }

  Widget _buildTextInputCard(AppPalette colors) {
    final hasDescriptionFocus = _descFocusNode.hasFocus ||
        _checklistLines.any((line) => line.focusNode.hasFocus);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasDescriptionFocus
              ? colors.fabDark.withValues(alpha: 0.5)
              : colors.border,
          width: hasDescriptionFocus ? 1.5 : 1.0,
        ),
        boxShadow: [
          if (hasDescriptionFocus)
            BoxShadow(
              color: colors.fabDark.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Toolbar row ──
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.edit_note_rounded,
                    size: 18, color: colors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Task description',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  padding: EdgeInsets.zero,
                  tooltip: AppLocalizations.of(context)!.checklistMode,
                  onPressed: _toggleChecklistMode,
                  icon: Icon(
                    _isChecklistMode
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _isChecklistMode
                        ? const Color(0xFFF6C844)
                        : colors.textSecondary,
                    size: 20,
                  ),
                ),
                // Clear button
                if (_plainDescription.isNotEmpty)
                  GestureDetector(
                    onTap: _clearDescription,
                    child: Icon(Icons.close_rounded,
                        size: 16,
                        color:
                            colors.textSecondary.withValues(alpha: 0.6)),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),
          if (_checklistLines.isNotEmpty)
            _buildChecklistEditor(colors)
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: TextField(
                controller: _descController,
                focusNode: _descFocusNode,
                autofocus: widget.task == null,
                decoration: InputDecoration(
                  hintText:
                      AppLocalizations.of(context)!.whatNeedsToBeDone,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintStyle: GoogleFonts.outfit(
                      fontSize: 17, color: colors.textSecondary),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                style: GoogleFonts.outfit(
                    fontSize: 18,
                    height: 1.55,
                    color: colors.textPrimary),
                maxLines: null,
                minLines: 5,
                onChanged: (_) {
                  setState(() {});
                  _checkUrlInSelection();
                },
                onTap: _checkUrlInSelection,
                onTapAlwaysCalled: true,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChecklistEditor(AppPalette colors) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 14, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < _checklistLines.length; index++)
            _buildChecklistLine(_checklistLines[index], index, colors),
        ],
      ),
    );
  }

  Widget _buildChecklistLine(
    _TaskChecklistLine line,
    int index,
    AppPalette colors,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          child: line.isChecklist
              ? IconButton(
                  tooltip: line.isComplete
                      ? AppLocalizations.of(context)!.pending
                      : AppLocalizations.of(context)!.done,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 40),
                  onPressed: () => _toggleChecklistLine(line),
                  icon: Icon(
                    line.isComplete
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: line.isComplete
                        ? const Color(0xFFF6C844)
                        : colors.textSecondary,
                    size: 22,
                  ),
                )
              : null,
        ),
        Expanded(
          child: Focus(
            onKeyEvent: (_, event) => _handleChecklistKey(line, event),
            child: TextField(
              key: ValueKey<int>(line.id),
              controller: line.controller,
              focusNode: line.focusNode,
              keyboardType: TextInputType.multiline,
              textInputAction: line.isChecklist
                  ? TextInputAction.next
                  : TextInputAction.newline,
              minLines: 1,
              maxLines: null,
              decoration: InputDecoration(
                hintText: line.controller.text.isEmpty
                    ? AppLocalizations.of(context)!.whatNeedsToBeDone
                    : null,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintStyle:
                    GoogleFonts.outfit(fontSize: 17, color: colors.textSecondary),
                isDense: true,
                contentPadding: const EdgeInsets.only(top: 7, bottom: 7),
              ),
              style: GoogleFonts.outfit(
                fontSize: 18,
                height: 1.55,
                color: line.isComplete
                    ? colors.textSecondary
                    : colors.textPrimary,
                decoration: line.isComplete
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                decorationColor: colors.textSecondary,
              ),
              onChanged: (_) {
                setState(() {});
                _checkUrlInController(line.controller);
              },
              onTap: () => _checkUrlInController(line.controller),
              onTapAlwaysCalled: true,
              onSubmitted:
                  line.isChecklist ? (_) => _addChecklistLine(index) : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUrlActionBar(AppPalette colors, String url) {
    final normalizedUrl = url.startsWith('http') ? url : 'https://$url';
    final platform = UrlUtils.identifyPlatform(normalizedUrl);

    Color bgColor = colors.fabDark.withValues(alpha: 0.08);
    Color borderColor = colors.fabDark.withValues(alpha: 0.2);
    Color fgColor = colors.fabDark;
    FaIconData? faIconData;
    String label = 'Open in browser';

    switch (platform) {
      case SocialPlatform.facebook:
        fgColor = const Color(0xFF1877F2);
        faIconData = FontAwesomeIcons.facebook;
        label = 'Open in Facebook app';
        break;
      case SocialPlatform.youtube:
        fgColor = const Color(0xFFFF0000);
        faIconData = FontAwesomeIcons.youtube;
        label = 'Open in YouTube app';
        break;
      case SocialPlatform.instagram:
        fgColor = const Color(0xFFE1306C);
        faIconData = FontAwesomeIcons.instagram;
        label = 'Open in Instagram app';
        break;
      case SocialPlatform.whatsapp:
        fgColor = const Color(0xFF25D366);
        faIconData = FontAwesomeIcons.whatsapp;
        label = 'Open in WhatsApp';
        break;
      case SocialPlatform.tiktok:
        fgColor = const Color(0xFF000000); // Or white in dark mode
        faIconData = FontAwesomeIcons.tiktok;
        label = 'Open in TikTok app';
        break;
      case SocialPlatform.telegram:
        fgColor = const Color(0xFF0088CC);
        faIconData = FontAwesomeIcons.telegram;
        label = 'Open in Telegram';
        break;
      case SocialPlatform.messenger:
        fgColor = const Color(0xFF0084FF);
        faIconData = FontAwesomeIcons.facebookMessenger;
        label = 'Open in Messenger';
        break;
      case SocialPlatform.wechat:
        fgColor = const Color(0xFF07C160);
        faIconData = FontAwesomeIcons.weixin;
        label = 'Open in WeChat';
        break;
      case SocialPlatform.other:
        break;
    }

    if (platform != SocialPlatform.other) {
      bgColor = fgColor.withValues(alpha: 0.10);
      borderColor = fgColor.withValues(alpha: 0.25);

      if (fgColor == const Color(0xFF000000) && colors.scaffoldBg.computeLuminance() < 0.2) {
        fgColor = Colors.white;
      }
    }

    return Container(
      key: const ValueKey('url_bar'),
      color: colors.scaffoldBg,
      padding: EdgeInsets.fromLTRB(
          16, 8, 16, MediaQuery.of(context).viewInsets.bottom > 0 ? 8 : 20),
      child: SafeArea(
        top: false,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              // Icon
              if (faIconData != null)
                FaIcon(faIconData, size: 20, color: fgColor)
              else
                Icon(Icons.open_in_browser_rounded, size: 20, color: fgColor),
              const SizedBox(width: 10),
              // Label + URL preview
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      url.length > 48 ? '${url.substring(0, 45)}…' : url,
                      style: GoogleFonts.outfit(
                        fontSize: 11,
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Copy button
              IconButton(
                tooltip: 'Copy URL',
                icon: Icon(Icons.copy_rounded,
                    size: 18, color: colors.textSecondary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: url));
                  AppSnackBar.success(
                    context,
                    'URL copied',
                    duration: const Duration(seconds: 1),
                  );
                },
              ),
              const SizedBox(width: 8),
              // Open button
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: fgColor,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.arrow_outward_rounded, size: 15),
                label: Text('Open',
                    style: GoogleFonts.outfit(fontSize: 13, color: fgColor == Colors.white ? Colors.black : Colors.white)),
                onPressed: () => UrlUtils.openUrl(url),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReminderCard() {
    return Material(
      color: Colors.blue.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _selectReminder(context),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.alarm_rounded,
                    color: Colors.blue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppDateUtils.formatReminder(_reminderTime!),
                      style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                          fontSize: 15),
                    ),
                    if (_isRecurring) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Next: ${AppDateUtils.formatReminder(AppDateUtils.calculateNextOccurrence(_reminderTime, _recurringInterval, customValue: _customIntervalValue, customUnit: _customIntervalUnit) ?? _reminderTime!, showYear: true)}',
                        style: TextStyle(
                            fontSize: 12,
                            color:
                                Colors.indigo.withValues(alpha: 0.9)),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.repeat_rounded,
                    size: 20, color: Colors.blue),
                onPressed: _showRecurrenceDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Recurrence dialogs
  // -------------------------------------------------------------------------

  Future<void> _showRecurrenceDialog() async {
    final result = await showDialog<RecurringInterval>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context)!.repeat),
        children: [
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, RecurringInterval.daily),
            child: Text(AppLocalizations.of(context)!.daily),
          ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, RecurringInterval.weekly),
            child: Text(AppLocalizations.of(context)!.weekly),
          ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, RecurringInterval.monthly),
            child: Text(AppLocalizations.of(context)!.monthly),
          ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, RecurringInterval.custom),
            child: Text(AppLocalizations.of(context)!.custom),
          ),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.pop(context, RecurringInterval.none),
            child: Text(AppLocalizations.of(context)!.none),
          ),
        ],
      ),
    );

    if (result == RecurringInterval.custom) {
      await _showCustomIntervalDialog();
      return;
    }

    if (result != null) {
      setState(() {
        _recurringInterval = result;
        _isRecurring = result != RecurringInterval.none;
      });
    }
  }

  Future<void> _showCustomIntervalDialog() async {
    int tempVal = _customIntervalValue ?? 1;
    CustomIntervalUnit tempUnit =
        _customIntervalUnit ?? CustomIntervalUnit.days;
    final controller =
        TextEditingController(text: tempVal.toString());

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateSB) {
          return AlertDialog(
            title: Text(AppLocalizations.of(context)!.customRepeat),
            content: Row(
              children: [
                Text(AppLocalizations.of(context)!.every),
                const SizedBox(width: 8),
                SizedBox(
                  width: 60,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(isDense: true),
                    controller: controller,
                    onChanged: (val) {
                      tempVal = int.tryParse(val) ?? 1;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<CustomIntervalUnit>(
                  value: tempUnit,
                  items: [
                    DropdownMenuItem(
                        value: CustomIntervalUnit.days,
                        child: Text(
                            AppLocalizations.of(context)!.days)),
                    DropdownMenuItem(
                        value: CustomIntervalUnit.weeks,
                        child: Text(
                            AppLocalizations.of(context)!.weeks)),
                    DropdownMenuItem(
                        value: CustomIntervalUnit.months,
                        child: Text(
                            AppLocalizations.of(context)!.months)),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setStateSB(() => tempUnit = val);
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () =>
                      Navigator.pop(context, false),
                  child:
                      Text(AppLocalizations.of(context)!.cancel)),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Save')),
            ],
          );
        },
      ),
    );

    if (confirmed == true) {
      setState(() {
        _customIntervalValue = tempVal;
        _customIntervalUnit = tempUnit;
        _recurringInterval = RecurringInterval.custom;
        _isRecurring = true;
      });
    }
  }

  // -------------------------------------------------------------------------
  // Date / time picker
  // -------------------------------------------------------------------------

  Future<void> _selectReminder(BuildContext context) async {
    final now = DateTime.now();
    DateTime initialDate = _reminderTime ?? now;
    if (initialDate.isBefore(now)) initialDate = now;

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: DateTime(2030),
    );
    if (date != null && context.mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime:
            TimeOfDay.fromDateTime(_reminderTime ?? DateTime.now()),
      );
      if (time != null) {
        setState(() {
          _reminderTime = DateTime(
              date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }
}
