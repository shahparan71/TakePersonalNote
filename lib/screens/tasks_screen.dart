import 'package:take_personal_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:take_personal_note/services/task_provider.dart';
import 'package:take_personal_note/utils/date_utils.dart';
import 'package:take_personal_note/utils/task_checklist_utils.dart';
import 'package:take_personal_note/widgets/app_snack_bar.dart';
import 'package:take_personal_note/widgets/delete_animation_dialog.dart';
import 'package:take_personal_note/widgets/sheet_safe_area.dart';
import 'package:take_personal_note/widgets/design_widgets.dart';
import 'package:take_personal_note/widgets/syncing_indicator.dart';
import 'package:take_personal_note/theme/app_colors.dart';

import '../models/task.dart';
import '../routes/app_routes.dart';
import '../services/google_drive_sync_service.dart';
import '../services/preference_service.dart';



class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedTaskIds = {};
  bool _selectionMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.scaffoldBg,
        leading: _selectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _selectionMode = false;
                    _selectedTaskIds.clear();
                  });
                },
              )
            : null,
        title: _selectionMode
            ? Text('${_selectedTaskIds.length} selected', style: GoogleFonts.caveat(fontWeight: FontWeight.w600, fontSize: 20))
            : Consumer<TaskProvider>(
                builder: (context, _, child) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildSyncIcon(),
                      Text(AppLocalizations.of(context)!.tasks, style: GoogleFonts.caveat(fontWeight: FontWeight.w600, fontSize: 32)),
                    ],
                  );
                },
              ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchTasks,
                filled: true,
                fillColor: colors.cardSurface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: colors.border)),
                prefixIcon: const Icon(Icons.search, size: 20),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (val) {
                Provider.of<TaskProvider>(context, listen: false).fetchTasks(query: val);
              },
            ),
          ),
        ),
        actions: [
          if (_selectionMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmAndDeleteSelected(),
              tooltip: AppLocalizations.of(context)!.deleteSelected,
            )
          else
            IconButton(
              icon: const Icon(Icons.tune),
              onPressed: () => _showFilterDialog(context),
              tooltip: AppLocalizations.of(context)!.filter,
            ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, child) {
          if (provider.tasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task_alt, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text(AppLocalizations.of(context)!.noTasksYet, style: GoogleFonts.outfit(color: Colors.grey[500], fontSize: 20)),
                ],
              ),
            );
          }

          final active = provider.tasks.where((t) => t.status != NoteTaskStatus.completed).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          final completed = provider.tasks.where((t) => t.status == NoteTaskStatus.completed).toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              ...active.map((t) => _buildTaskTile(context, t)),
              if (completed.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    AppLocalizations.of(context)!.completed,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                ...completed.map((t) => _buildTaskTile(context, t, isCompletedSection: true)),
              ],
            ],
          );
        },
      ),
      floatingActionButton: DesignFab(
        heroTag: 'tasks_fab',
        onPressed: () => Navigator.pushNamed(context, AppRoutes.taskEdit),
      ),
    );
  }

  Widget _buildTaskTile(BuildContext context, Task task, {bool isCompletedSection = false}) {
    final isCompleted = task.status == NoteTaskStatus.completed;
    final priorityColor = _priorityColor(task.priority);
    final colors = context.appColors;
    final description = TaskChecklistUtils.plainText(task.description);

    final bool isSelected = _selectedTaskIds.contains(task.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.withValues(alpha: 0.10) : colors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isSelected ? Colors.blue.withValues(alpha: 0.3) : colors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            if (_selectionMode) {
              setState(() {
                if (task.id != null) {
                  if (_selectedTaskIds.contains(task.id)) {
                    _selectedTaskIds.remove(task.id);
                    if (_selectedTaskIds.isEmpty) _selectionMode = false;
                  } else {
                    _selectedTaskIds.add(task.id!);
                  }
                }
              });
            } else {
              Navigator.pushNamed(context, AppRoutes.taskEdit, arguments: {'task': task});
            }
          },
          onLongPress: () {
            // Enter multi-select mode on long press
            setState(() {
              _selectionMode = true;
              if (task.id != null) _selectedTaskIds.add(task.id!);
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                Checkbox(
                  value: isCompleted,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  onChanged: (val) async {
                    final messenger = ScaffoldMessenger.of(context);
                    final palette = context.appColors;
                    final taskUpdatedMessage = AppLocalizations.of(context)!.taskUpdated;
                    final updated = task.copyWith(
                      status: val == true ? NoteTaskStatus.completed : NoteTaskStatus.pending,
                      updatedAt: DateTime.now(),
                    );
                    await Provider.of<TaskProvider>(context, listen: false).updateTask(updated);
                    AppSnackBar.showWithMessenger(
                      messenger,
                      message: taskUpdatedMessage,
                      type: AppSnackBarType.success,
                      palette: palette,
                    );
                  },
                ),
                Container(width: 3, height: 40, decoration: BoxDecoration(color: priorityColor, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                          color: isCompleted ? Colors.grey : Colors.black87,
                        ),
                      ),
                      if (description.isNotEmpty)
                        Text(
                          description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      if (task.reminderTime != null) _buildReminderRow(task),
                      _buildCreatedDateRow(task),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmAndDeleteSelected() async {
    if (_selectedTaskIds.isEmpty) return;
    // Capture context-dependent objects before the first async gap.
    final provider = Provider.of<TaskProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete selected tasks?'),
        content: Text('Delete ${_selectedTaskIds.length} selected task(s)? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final count = _selectedTaskIds.length;
    final idsToDelete = _selectedTaskIds.toList();
    await DeleteAnimationDialog.show(
      context,
      onDelete: () => provider.deleteTasks(idsToDelete),
    );
    if (!mounted) return;
    setState(() {
      _selectionMode = false;
      _selectedTaskIds.clear();
    });
    if (mounted) {
      AppSnackBar.show(
        context,
        message: count > 1 ? l10n.tasksDeleted : l10n.taskDeleted,
      );
    }
  }

  Widget _buildCreatedDateRow(Task task) {
    final now = DateTime.now();
    final created = task.createdAt;
    final String formatted = created.year == now.year
      ? DateFormat('MMM d, h:mm a').format(created)
      : DateFormat('MMM d, yyyy, h:mm a').format(created);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined, size: 11, color: Colors.grey[500]),
          const SizedBox(width: 4),
          Text(
            formatted,
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderRow(Task task) {
    final bool isExpired = task.reminderTime != null &&
        task.reminderTime!.isBefore(DateTime.now()) &&
        !task.isRecurring;
    DateTime? displayTime = task.reminderTime;
    if (task.reminderTime != null && task.isRecurring && task.reminderTime!.isBefore(DateTime.now())) {
      displayTime = AppDateUtils.calculateNextOccurrence(task.reminderTime, task.recurringInterval) ??
          task.reminderTime;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.alarm, size: 12, color: isExpired ? Colors.red : Colors.blue),
          const SizedBox(width: 4),
          Text(
            isExpired ? 'Expired'  : AppDateUtils.formatReminder(displayTime!),
            style: TextStyle(fontSize: 11, color: isExpired ? Colors.red : Colors.blue),
          ),
        ],
      ),
    );
  }

  Color _priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.high:
        return Colors.red;
    }
  }

  void _showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SheetSafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              ListTile(title: Text(AppLocalizations.of(context)!.filterByPriority, style: TextStyle(fontWeight: FontWeight.bold))),
              ...TaskPriority.values.map(
                (p) => ListTile(
                  title: Text(p.name[0].toUpperCase() + p.name.substring(1)),
                  onTap: () {
                    Provider.of<TaskProvider>(context, listen: false).fetchTasks(priority: p);
                    Navigator.pop(context);
                  },
                ),
              ),
              const Divider(),
              ListTile(title: Text(AppLocalizations.of(context)!.filterByStatus, style: TextStyle(fontWeight: FontWeight.bold))),
              ...NoteTaskStatus.values.map(
                (s) => ListTile(
                  title: Text(s.name[0].toUpperCase() + s.name.substring(1)),
                  onTap: () {
                    Provider.of<TaskProvider>(context, listen: false).fetchTasks(status: s);
                    Navigator.pop(context);
                  },
                ),
              ),
              ListTile(
                title: Text(AppLocalizations.of(context)!.clearFilters, style: TextStyle(color: Colors.blue)),
                onTap: () {
                  Provider.of<TaskProvider>(context, listen: false).fetchTasks();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSyncIcon() {
    return Consumer<GoogleDriveSyncService>(
      builder: (context, syncService, _) {
        if (!syncService.isSignedIn) return const SizedBox.shrink();

        return FutureBuilder<bool>(
          future: PreferenceService().isTasksPendingDriveSync(),
          builder: (context, snapshot) {
            final isPending = snapshot.data ?? false;

            if (syncService.isSyncing) {
              return const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: SyncingIndicator(),
              );
            }

            if (isPending) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: InkWell(
                  onTap: () {
                    syncService.syncToDrive();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: const Icon(Icons.cloud_upload_outlined, color: Colors.orange, size: 24),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }
}
