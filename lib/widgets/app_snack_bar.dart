import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:take_personal_note/theme/app_colors.dart';

enum AppSnackBarType { info, success, warning, error }

/// Single centralized entry point for displaying custom auto-dismissing
/// SnackBars across the app.
class AppSnackBar {
  const AppSnackBar._();

  static const Duration defaultDuration = Duration(seconds: 3);
  static const Duration defaultErrorDuration = Duration(seconds: 6);

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    EdgeInsetsGeometry? margin,
  }) {
    if (!context.mounted) return null;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return null;

    final palette = Theme.of(context).extension<AppPalette>();
    return showWithMessenger(
      messenger,
      message: message,
      type: type,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
      margin: margin,
      palette: palette,
    );
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>
      showWithMessenger(
    ScaffoldMessengerState messenger, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    EdgeInsetsGeometry? margin,
    AppPalette? palette,
  }) {
    // Ensure only one SnackBar is visible at a time.
    messenger.hideCurrentSnackBar();

    final effectiveDuration = duration ??
        (type == AppSnackBarType.error
            ? defaultErrorDuration
            : defaultDuration);

    late final ScaffoldFeatureController<SnackBar, SnackBarClosedReason>
        controller;

    void closeSafely() {
      try {
        controller.close();
      } catch (_) {}
    }

    final snackBar = SnackBar(
      duration: effectiveDuration,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: margin ?? const EdgeInsets.fromLTRB(16, 0, 16, 16),
      dismissDirection: DismissDirection.horizontal,
      content: _AppSnackBarContent(
        message: message,
        type: type,
        duration: effectiveDuration,
        palette: palette,
        actionLabel: actionLabel,
        onAction: actionLabel != null && onAction != null
            ? () {
                closeSafely();
                onAction();
              }
            : null,
        onClose: closeSafely,
      ),
    );

    controller = messenger.showSnackBar(snackBar);

    // Explicitly auto-dismiss even when an action or accessibility service
    // would otherwise keep the SnackBar pinned.
    final timer = Timer(effectiveDuration, closeSafely);
    controller.closed.whenComplete(timer.cancel);

    return controller;
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
    EdgeInsetsGeometry? margin,
  }) =>
      show(
        context,
        message: message,
        type: AppSnackBarType.info,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        margin: margin,
      );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? success(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
    EdgeInsetsGeometry? margin,
  }) =>
      show(
        context,
        message: message,
        type: AppSnackBarType.success,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        margin: margin,
      );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? warning(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
    EdgeInsetsGeometry? margin,
  }) =>
      show(
        context,
        message: message,
        type: AppSnackBarType.warning,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        margin: margin,
      );

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
    EdgeInsetsGeometry? margin,
  }) =>
      show(
        context,
        message: message,
        type: AppSnackBarType.error,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        margin: margin,
      );
}

class _AppSnackBarContent extends StatelessWidget {
  static const int _maxMessageLines = 3;
  static const double _iconBoxSize = 38;
  static const double _closeButtonSize = 28;
  static const double _iconTextGap = 12;
  static const double _actionCloseGap = 6;

  final String message;
  final AppSnackBarType type;
  final Duration duration;
  final AppPalette? palette;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onClose;

  const _AppSnackBarContent({
    required this.message,
    required this.type,
    required this.duration,
    required this.onClose,
    this.palette,
    this.actionLabel,
    this.onAction,
  });

  bool _doesMessageOverflow(
    BuildContext context, {
    required double maxWidth,
    required TextStyle style,
  }) {
    if (maxWidth <= 0) return false;
    final painter = TextPainter(
      text: TextSpan(text: message, style: style),
      maxLines: _maxMessageLines,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maxWidth);
    final overflow = painter.didExceedMaxLines;
    painter.dispose();
    return overflow;
  }

  void _showErrorDetails(BuildContext context) {
    final navigator = Navigator.maybeOf(context);
    if (navigator == null) return;
    final capturedThemes = InheritedTheme.capture(
      from: context,
      to: navigator.context,
    );
    final resolvedPalette =
        palette ?? Theme.of(context).extension<AppPalette>();
    onClose();
    navigator.push(
      DialogRoute<void>(
        context: navigator.context,
        themes: capturedThemes,
        builder: (_) => _ErrorDetailsDialog(
          message: message,
          palette: resolvedPalette,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isError = type == AppSnackBarType.error;
    final hasCustomAction = actionLabel != null && onAction != null;
    final startColor = isError ? const Color(0xFFC62828) : const Color(0xFF1B7F4B);
    final endColor = isError ? const Color(0xFFE53935) : const Color(0xFF259A5D);
    const textColor = Colors.white;
    final messageStyle = GoogleFonts.outfit(
      color: textColor,
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      height: 1.28,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startColor, endColor],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: startColor.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableWithoutAction = (constraints.maxWidth -
                        _iconBoxSize -
                        _iconTextGap -
                        _actionCloseGap -
                        _closeButtonSize)
                    .clamp(0.0, double.infinity);
                final showDetailsButton = isError &&
                    !hasCustomAction &&
                    _doesMessageOverflow(
                      context,
                      maxWidth: availableWithoutAction,
                      style: messageStyle,
                    );

                Widget buildMessageColumn({
                  required bool enableTapForDetails,
                  required bool showTapHint,
                }) {
                  final column = Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _titleLabel(type),
                        style: GoogleFonts.outfit(
                          color: Colors.white.withValues(alpha: 0.86),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        message,
                        maxLines: _maxMessageLines,
                        overflow: TextOverflow.ellipsis,
                        style: messageStyle,
                      ),
                      if (showTapHint) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Tap for full details',
                          style: GoogleFonts.outfit(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor:
                                Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ],
                  );
                  if (!enableTapForDetails) return column;
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _showErrorDetails(context),
                    child: column,
                  );
                }

                final effectiveActionLabel =
                    hasCustomAction ? actionLabel! : (showDetailsButton ? 'Details' : null);
                final VoidCallback? effectiveOnAction = hasCustomAction
                    ? onAction
                    : (showDetailsButton
                        ? () => _showErrorDetails(context)
                        : null);

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: _iconBoxSize,
                      height: _iconBoxSize,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                          width: 0.8,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(_iconData(type), color: textColor, size: 20),
                    ),
                    const SizedBox(width: _iconTextGap),
                    Expanded(
                      child: isError && hasCustomAction
                          ? LayoutBuilder(
                              builder: (context, textConstraints) {
                                final overflow = _doesMessageOverflow(
                                  context,
                                  maxWidth: textConstraints.maxWidth,
                                  style: messageStyle,
                                );
                                return buildMessageColumn(
                                  enableTapForDetails: overflow,
                                  showTapHint: overflow,
                                );
                              },
                            )
                          : buildMessageColumn(
                              enableTapForDetails: showDetailsButton,
                              showTapHint: false,
                            ),
                    ),
                    if (effectiveActionLabel != null &&
                        effectiveOnAction != null) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: effectiveOnAction,
                        style: TextButton.styleFrom(
                          foregroundColor: textColor,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          minimumSize: const Size(0, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 0.8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          effectiveActionLabel,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.25,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: _actionCloseGap),
                    Material(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onClose,
                        customBorder: const CircleBorder(),
                        child: Tooltip(
                          message: 'Close',
                          child: SizedBox(
                            width: _closeButtonSize,
                            height: _closeButtonSize,
                            child: const Icon(
                              Icons.close_rounded,
                              size: 15,
                              color: textColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          _AutoDismissProgressBar(
            duration: duration,
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  static String _titleLabel(AppSnackBarType type) {
    switch (type) {
      case AppSnackBarType.success:
        return 'SUCCESS';
      case AppSnackBarType.warning:
        return 'WARNING';
      case AppSnackBarType.error:
        return 'ERROR';
      case AppSnackBarType.info:
        return 'INFO';
    }
  }

  static IconData _iconData(AppSnackBarType type) {
    switch (type) {
      case AppSnackBarType.success:
        return Icons.check_circle_rounded;
      case AppSnackBarType.warning:
        return Icons.warning_rounded;
      case AppSnackBarType.error:
        return Icons.error_rounded;
      case AppSnackBarType.info:
        return Icons.info_rounded;
    }
  }
}

class _ErrorDetailsDialog extends StatefulWidget {
  final String message;
  final AppPalette? palette;

  const _ErrorDetailsDialog({
    required this.message,
    this.palette,
  });

  @override
  State<_ErrorDetailsDialog> createState() => _ErrorDetailsDialogState();
}

class _ErrorDetailsDialogState extends State<_ErrorDetailsDialog> {
  static const Color _errorAccent = Color(0xFFC62828);
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyMessage() async {
    await Clipboard.setData(ClipboardData(text: widget.message));
    if (!mounted) return;
    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = widget.palette ?? theme.extension<AppPalette>();
    final surfaceColor = colors?.cardSurface ?? theme.colorScheme.surface;
    final primaryText = colors?.textPrimary ?? theme.colorScheme.onSurface;
    final secondaryText =
        colors?.textSecondary ?? theme.colorScheme.onSurfaceVariant;
    final borderColor = colors?.border ?? theme.dividerColor;
    final maxBodyHeight = MediaQuery.sizeOf(context).height * 0.5;

    return AlertDialog(
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _errorAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.error_rounded,
              color: _errorAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Error Details',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: primaryText,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxBodyHeight),
        child: Container(
          width: double.maxFinite,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: borderColor.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              widget.message,
              style: GoogleFonts.outfit(
                fontSize: 13.5,
                height: 1.45,
                color: primaryText,
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: _copyMessage,
          icon: Icon(
            _copied ? Icons.check_rounded : Icons.copy_rounded,
            size: 16,
            color: _copied ? const Color(0xFF1B7F4B) : secondaryText,
          ),
          label: Text(
            _copied ? 'Copied' : 'Copy',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w600,
              color: _copied ? const Color(0xFF1B7F4B) : secondaryText,
            ),
          ),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(
            backgroundColor: _errorAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            'Close',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _AutoDismissProgressBar extends StatefulWidget {
  final Duration duration;
  final Color color;

  const _AutoDismissProgressBar({
    required this.duration,
    required this.color,
  });

  @override
  State<_AutoDismissProgressBar> createState() =>
      _AutoDismissProgressBarState();
}

class _AutoDismissProgressBarState extends State<_AutoDismissProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      width: double.infinity,
      color: widget.color.withValues(alpha: 0.12),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (1.0 - _controller.value).clamp(0.0, 1.0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(3),
                ),
                gradient: LinearGradient(
                  colors: [
                    widget.color.withValues(alpha: 0.65),
                    widget.color,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
