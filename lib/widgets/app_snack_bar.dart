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

    void closeSafely() {
      try {
        controller.close();
      } catch (_) {}
    }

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
    final timer = Timer(duration, closeSafely);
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

  @override
  Widget build(BuildContext context) {
    const startGreen = Color(0xFF1B7F4B);
    const endGreen = Color(0xFF259A5D);
    const textColor = Colors.white;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [startGreen, endGreen],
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
            color: startGreen.withValues(alpha: 0.35),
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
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
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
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
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          color: textColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          height: 1.28,
                        ),
                      ),
                    ],
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: onAction,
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
                      actionLabel!,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.25,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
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
                        width: 28,
                        height: 28,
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
