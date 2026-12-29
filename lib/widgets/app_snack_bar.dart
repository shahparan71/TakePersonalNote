import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:take_personal_note/theme/app_colors.dart';

enum AppSnackBarType { info, success, warning, error }

/// Single centralized entry point for displaying custom auto-dismissing
/// SnackBars across the app.
class AppSnackBar {
  const AppSnackBar._();

  static const Duration defaultDuration = Duration(seconds: 3);

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? show(
    BuildContext context, {
    required String message,
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = defaultDuration,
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
    Duration duration = defaultDuration,
    EdgeInsetsGeometry? margin,
    AppPalette? palette,
  }) {
    // Ensure only one SnackBar is visible at a time.
    messenger.hideCurrentSnackBar();

    late final ScaffoldFeatureController<SnackBar, SnackBarClosedReason>
        controller;

    final snackBar = SnackBar(
      duration: duration,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: margin ?? const EdgeInsets.fromLTRB(16, 0, 16, 16),
      dismissDirection: DismissDirection.horizontal,
      content: _AppSnackBarContent(
        message: message,
        type: type,
        duration: duration,
        palette: palette,
        actionLabel: actionLabel,
        onAction: actionLabel != null && onAction != null
            ? () {
                controller.close();
                onAction();
              }
            : null,
      ),
    );

    controller = messenger.showSnackBar(snackBar);

    // Explicitly auto-dismiss even when an action or accessibility service
    // would otherwise keep the SnackBar pinned.
    final timer = Timer(duration, () {
      try {
        controller.close();
      } catch (_) {}
    });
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
    Duration duration = defaultDuration,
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
  final String message;
  final AppSnackBarType type;
  final Duration duration;
  final AppPalette? palette;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _AppSnackBarContent({
    required this.message,
    required this.type,
    required this.duration,
    this.palette,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final activePalette = palette ?? Theme.of(context).extension<AppPalette>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = _accentColor(type);
    final backgroundColor = isDark
        ? (activePalette?.cardSurface ?? const Color(0xFF2C2C2E))
        : (activePalette?.toolbarDark ?? const Color(0xFF1E1E1E));
    final textColor = isDark
        ? (activePalette?.textPrimary ?? const Color(0xFFF2F2F7))
        : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(_iconData(type), color: accentColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      color: textColor,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: accentColor,
                      backgroundColor: accentColor.withValues(alpha: 0.12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      actionLabel!,
                      style: GoogleFonts.outfit(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          _AutoDismissProgressBar(
            duration: duration,
            color: accentColor,
          ),
        ],
      ),
    );
  }

  static Color _accentColor(AppSnackBarType type) {
    switch (type) {
      case AppSnackBarType.success:
        return AppPalette.accentGreen;
      case AppSnackBarType.warning:
        return const Color(0xFFF59E0B);
      case AppSnackBarType.error:
        return AppPalette.actionDelete;
      case AppSnackBarType.info:
        return AppPalette.accentTeal;
    }
  }

  static IconData _iconData(AppSnackBarType type) {
    switch (type) {
      case AppSnackBarType.success:
        return Icons.check_circle_outline_rounded;
      case AppSnackBarType.warning:
        return Icons.warning_amber_rounded;
      case AppSnackBarType.error:
        return Icons.error_outline_rounded;
      case AppSnackBarType.info:
        return Icons.info_outline_rounded;
    }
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
    return SizedBox(
      height: 2.5,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: (1.0 - _controller.value).clamp(0.0, 1.0),
            child: ColoredBox(color: widget.color),
          );
        },
      ),
    );
  }
}
