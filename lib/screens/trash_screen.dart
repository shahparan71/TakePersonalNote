import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:take_personal_note/l10n/app_localizations.dart';
import 'package:take_personal_note/models/note.dart';
import 'package:take_personal_note/services/folder_provider.dart';
import 'package:take_personal_note/services/google_drive_sync_service.dart';
import 'package:take_personal_note/services/note_provider.dart';
import 'package:take_personal_note/theme/app_colors.dart';
import 'package:take_personal_note/utils/date_utils.dart';
import 'package:take_personal_note/utils/note_utils.dart';
import 'package:take_personal_note/widgets/app_snack_bar.dart';
import 'package:take_personal_note/widgets/delete_animation_dialog.dart';
import 'package:take_personal_note/widgets/sheet_safe_area.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBg,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l10n.trash,
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
          ),
        ),
        actions: [
          Consumer<NoteProvider>(
            builder: (context, provider, _) {
              if (provider.trashedNotes.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton.icon(
                  onPressed: () => _confirmClearAll(context, provider),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: Text(
                    l10n.clearAll,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppPalette.actionDelete,
                    backgroundColor: AppPalette.actionDelete.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<NoteProvider>(
        builder: (context, provider, _) {
          final notes = provider.trashedNotes;
          if (notes.isEmpty) {
            return _EmptyTrashState(colors: colors, l10n: l10n);
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: _TrashInfoBanner(
                  count: notes.length,
                  colors: colors,
                  l10n: l10n,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: notes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return _TrashNoteCard(
                      note: note,
                      onTap: () => _showNotePreviewSheet(context, provider, note),
                      onRestore: () => _restoreNote(context, provider, note),
                      onDelete: () => _confirmDeleteSingle(context, provider, note),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _restoreNote(
    BuildContext context,
    NoteProvider provider,
    MyNote note,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final palette = context.appColors;
    await provider.restoreNote(note);
    AppSnackBar.showWithMessenger(
      messenger,
      message: l10n.noteRestored,
      type: AppSnackBarType.success,
      actionLabel: 'Undo',
      onAction: () => provider.trashNote(note),
      palette: palette,
    );
  }

  Future<void> _confirmDeleteSingle(
    BuildContext context,
    NoteProvider provider,
    MyNote note,
  ) async {
    final noteId = note.id;
    if (noteId == null) return;

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteForeverTitle),
        content: Text(l10n.deleteForeverConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: AppPalette.actionDelete,
            ),
            child: Text(l10n.deleteForever),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final palette = context.appColors;
    await DeleteAnimationDialog.show(
      context,
      onDelete: () => provider.deleteNotePermanent(noteId),
    );
    AppSnackBar.showWithMessenger(
      messenger,
      message: l10n.noteDeleted,
      palette: palette,
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    NoteProvider provider,
  ) async {
    final count = provider.trashedNotes.length;
    if (count == 0) return;

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.emptyTrashTitle),
        content: Text(l10n.emptyTrashConfirmation(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppPalette.actionDelete,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.clearAll),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final palette = context.appColors;
    final folders = Provider.of<FolderProvider>(context, listen: false).folders;
    Future<GoogleDriveSyncResult?>? clearFuture;
    await DeleteAnimationDialog.show(
      context,
      onDelete: () {
        clearFuture = provider.clearTrash(folders: folders);
        return clearFuture!;
      },
    );
    final driveResult = await (clearFuture ?? provider.clearTrash(folders: folders));
    final String message;
    final AppSnackBarType type;
    if (driveResult == null) {
      message = l10n.trashCleared;
      type = AppSnackBarType.success;
    } else if (driveResult.success) {
      message = l10n.trashClearedAndSynced;
      type = AppSnackBarType.success;
    } else {
      message = l10n.trashClearedDriveSyncFailed;
      type = AppSnackBarType.warning;
    }
    AppSnackBar.showWithMessenger(
      messenger,
      message: message,
      type: type,
      palette: palette,
    );
  }

  Future<void> _showNotePreviewSheet(
    BuildContext context,
    NoteProvider provider,
    MyNote note,
  ) async {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final plainText = NoteUtils.getPlainText(note.content).trim();
    final hasTitle = note.title.trim().isNotEmpty;
    final displayTitle = NoteUtils.getDisplayTitle(
      title: note.title,
      content: note.content,
      fallbackTitle: l10n.untitled,
    );
    final isCompletelyEmpty = !hasTitle && plainText.isEmpty;
    final badgeColor = _getNoteBadgeColor(note);
    final deletedAt = note.deletedAt ?? note.updatedAt;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.72;
        return SheetSafeArea(
          includeNavBar: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          _getNoteIcon(note.type),
                          color: badgeColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayTitle,
                              style: GoogleFonts.outfit(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontStyle: isCompletelyEmpty
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                                color: isCompletelyEmpty
                                    ? colors.textSecondary
                                    : colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  l10n.deletedLabel(
                                    AppDateUtils.formatNoteDate(deletedAt),
                                  ),
                                  style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                if (note.category != null &&
                                    note.category!.trim().isNotEmpty)
                                  _CategoryChip(
                                    label: note.category!.trim(),
                                    colors: colors,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(height: 1, color: colors.border),
                  const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Text(
                        plainText.isNotEmpty
                            ? plainText
                            : l10n.emptyNotePreview,
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          height: 1.5,
                          fontStyle: plainText.isNotEmpty
                              ? FontStyle.normal
                              : FontStyle.italic,
                          color: plainText.isNotEmpty
                              ? colors.textPrimary
                              : colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _confirmDeleteSingle(context, provider, note);
                          },
                          icon: const Icon(
                            Icons.delete_forever_rounded,
                            size: 18,
                          ),
                          label: Text(
                            l10n.deleteForever,
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppPalette.actionDelete,
                            side: BorderSide(
                              color: AppPalette.actionDelete.withValues(alpha: 0.4),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            _restoreNote(context, provider, note);
                          },
                          icon: const Icon(Icons.restore_rounded, size: 18),
                          label: Text(
                            l10n.restore,
                            style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.fabDark,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyTrashState extends StatelessWidget {
  final AppPalette colors;
  final AppLocalizations l10n;

  const _EmptyTrashState({required this.colors, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: colors.cardSurface,
                shape: BoxShape.circle,
                border: Border.all(color: colors.border),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                size: 40,
                color: colors.textSecondary.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.trashIsEmpty,
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.trashIsEmptyDesc,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 13,
                height: 1.4,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrashInfoBanner extends StatelessWidget {
  final int count;
  final AppPalette colors;
  final AppLocalizations l10n;

  const _TrashInfoBanner({
    required this.count,
    required this.colors,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: colors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.trashItemsCount(count),
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.trashAutoDeleteNotice,
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    height: 1.35,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrashNoteCard extends StatelessWidget {
  final MyNote note;
  final VoidCallback onTap;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _TrashNoteCard({
    required this.note,
    required this.onTap,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;

    final hasTitle = note.title.trim().isNotEmpty;
    final plainText = NoteUtils.getPlainText(note.content).trim();
    final isCompletelyEmpty = !hasTitle && plainText.isEmpty;
    final displayTitle = NoteUtils.getDisplayTitle(
      title: note.title,
      content: note.content,
      fallbackTitle: l10n.untitled,
    );
    final snippet = NoteUtils.getPreviewSnippet(
      title: note.title,
      content: note.content,
    );
    final badgeColor = _getNoteBadgeColor(note);
    final deletedAt = note.deletedAt ?? note.updatedAt;
    final hasCategory = note.category != null && note.category!.trim().isNotEmpty;

    return Material(
      color: colors.noteCardTint(note.color),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  _getNoteIcon(note.type),
                  color: badgeColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontStyle: isCompletelyEmpty
                            ? FontStyle.italic
                            : FontStyle.normal,
                        color: isCompletelyEmpty
                            ? colors.textSecondary
                            : colors.textPrimary,
                      ),
                    ),
                    if (snippet.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          height: 1.3,
                          color: colors.textSecondary,
                        ),
                      ),
                    ] else if (isCompletelyEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.emptyNotePreview,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: colors.textSecondary.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (hasCategory)
                          _CategoryChip(
                            label: note.category!.trim(),
                            colors: colors,
                          ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 12,
                              color: colors.textSecondary.withValues(alpha: 0.8),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.deletedLabel(
                                AppDateUtils.formatNoteDate(deletedAt),
                              ),
                              style: GoogleFonts.outfit(
                                fontSize: 11,
                                color: colors.textSecondary.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionCircleButton(
                    icon: Icons.restore_rounded,
                    color: colors.fabDark,
                    tooltip: l10n.restore,
                    onPressed: onRestore,
                  ),
                  const SizedBox(height: 6),
                  _ActionCircleButton(
                    icon: Icons.delete_forever_rounded,
                    color: AppPalette.actionDelete,
                    tooltip: l10n.deleteForever,
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final AppPalette colors;

  const _CategoryChip({required this.label, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colors.fabDark.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.outfit(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: colors.fabDark,
        ),
      ),
    );
  }
}

class _ActionCircleButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _ActionCircleButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 19, color: color),
      style: IconButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        minimumSize: const Size(36, 36),
        maximumSize: const Size(36, 36),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

Color _getNoteBadgeColor(MyNote note) {
  switch (note.color) {
    case 0xFFFFCDD2:
    case 0xFFF8BBD0:
      return const Color(0xFFF87171);
    case 0xFFE1BEE7:
    case 0xFFC5CAE9:
      return const Color(0xFF8B5CF6);
    case 0xFFBBDEFB:
    case 0xFFB2EBF2:
      return const Color(0xFF3B82F6);
    case 0xFFC8E6C9:
    case 0xFFDCEDC8:
      return const Color(0xFF10B981);
    case 0xFFF0F4C3:
    case 0xFFFFF9C4:
    case 0xFFFFE0B2:
      return const Color(0xFFF59E0B);
    case 0xFFFFFFFF:
    default:
      if (note.color != 0xFFFFFFFF &&
          note.color != AppPalette.themeDefaultNoteColor) {
        return Color(note.color);
      }
      const defaultPalette = [
        Color(0xFF3B82F6),
        Color(0xFFF59E0B),
        Color(0xFF10B981),
        Color(0xFFF87171),
        Color(0xFF8B5CF6),
      ];
      final id = note.id ?? 0;
      return defaultPalette[id.abs() % defaultPalette.length];
  }
}

IconData _getNoteIcon(NoteType type) {
  switch (type) {
    case NoteType.checklist:
      return Icons.checklist_rounded;
    case NoteType.image:
      return Icons.image_rounded;
    case NoteType.voice:
      return Icons.mic_rounded;
    case NoteType.text:
      return Icons.description_rounded;
  }
}
