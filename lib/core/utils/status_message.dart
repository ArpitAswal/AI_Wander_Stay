import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:wander_stay/core/constants/app_dimens.dart';

import '../extensions/media_query_extension.dart';
import '../theme/app_colors.dart';
import '../localization/app_locale.dart';

/// Message severity / type.
enum MessageType { success, error, warning }

/// Which screen edge the message occupies.
enum MessageSlot { top, bottom }

/// Configuration representing a requested message overlay.
class MessageConfig {
  final String message;
  final MessageType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final MessageSlot slot;

  const MessageConfig({
    required this.message,
    required this.type,
    required this.slot,
    this.duration = const Duration(seconds: 2),
    this.actionLabel,
    this.onAction,
  });

  /// Higher number = higher priority.
  /// This dictates whether an incoming message can preempt the active/pending one.
  int get _priority {
    switch (type) {
      case MessageType.error:
        return 3;
      case MessageType.warning:
        return 2;
      case MessageType.success:
        return 1;
    }
  }
}

/// A slide-in / slide-out overlay entry backed by an [AnimationController]
/// to manage transitions smoothly.
class _AnimatedMessageOverlay extends StatefulWidget {
  final MessageSlot slot;
  final MessageType type;
  final String displayMessage;
  final Duration displayDuration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  const _AnimatedMessageOverlay({
    super.key,
    required this.slot,
    required this.type,
    required this.displayMessage,
    required this.displayDuration,
    required this.onDismissed,
    this.actionLabel,
    this.onAction,
  });

  @override
  State<_AnimatedMessageOverlay> createState() =>
      _AnimatedMessageOverlayState();
}

class _AnimatedMessageOverlayState extends State<_AnimatedMessageOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // Bottom slot messages slide up from below the screen.
    // Top slot messages slide down from above the screen.
    final beginOffset = widget.slot == MessageSlot.bottom
        ? const Offset(0, 1)
        : const Offset(0, -1);

    _slideAnimation = Tween<Offset>(
      begin: beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();

    // Auto-dismiss the message after its defined display duration has passed.
    _autoDismissTimer = Timer(widget.displayDuration, dismiss);
  }

  /// Initiates the reverse exit transition and calls the onDismissed callback
  /// once the animation has completed.
  void dismiss() {
    _autoDismissTimer?.cancel();
    if (!mounted) {
      widget.onDismissed();
      return;
    }
    _controller.reverse().then((_) {
      if (mounted) widget.onDismissed();
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getColors(widget.type, context);
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // final double topInset = topPadding + 16;
    // final double bottomInset = bottomPadding + 16;

    return Positioned(
      top: widget.slot == MessageSlot.top ? topPadding : null,
      bottom: widget.slot == MessageSlot.bottom ? bottomPadding : null,
      left: context.horizontalPadding,
      right: context.horizontalPadding,
      child: SlideTransition(
        position: _slideAnimation,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onVerticalDragEnd: (_) => dismiss(),
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              decoration: BoxDecoration(
                color: colors['background'],
                borderRadius: BorderRadius.circular(context.screenWidth * 0.04),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(_getIcon(widget.type), color: colors['icon']),
                  const SizedBox(width: AppDimens.spacingSmall),
                  Expanded(
                    child: Text(
                      widget.displayMessage,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (widget.actionLabel != null && widget.onAction != null)
                    TextButton(
                      onPressed: () {
                        widget.onAction!();
                        dismiss();
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(Colors.white),
                        foregroundColor: WidgetStatePropertyAll(
                          colors['background'],
                        ),
                        padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(
                              context.screenWidth * 0.02,
                            ),
                          ),
                        ),
                      ),
                      child: Text(
                        widget.actionLabel!,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colors['background'],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tracks details of currently rendering messages on the screen.
class _LiveMessage {
  final OverlayEntry entry;
  final _AnimatedMessageOverlayState? state;
  final MessageConfig config;
  final MessageSlot slot;
  bool isDismissing = false;

  _LiveMessage(this.entry, this.state, this.config, this.slot);

  void dismiss() {
    if (state != null) {
      state!.dismiss();
    } else {
      if (entry.mounted) {
        entry.remove();
      }
    }
  }
}

/// Simple wrapper containing both the overlay configuration and final translated message string.
class _MessageConfigWithDisplay {
  final MessageConfig config;
  final String displayMessage;

  _MessageConfigWithDisplay(this.config, this.displayMessage);
}

/// Coordinates message overlays, priority resolution, and transition queuing.
class _MessageManager {
  _MessageManager._();
  static final instance = _MessageManager._();

  // Actively showing message reference for each slot.
  _LiveMessage? _topMessage;
  _LiveMessage? _bottomMessage;

  // Queued message configuration for each slot (to show after the active one finishes its exit animation).
  _MessageConfigWithDisplay? _pendingTop;
  _MessageConfigWithDisplay? _pendingBottom;

  // Scheduling locks to prevent redundant microtask scheduling.
  bool _topScheduled = false;
  bool _bottomScheduled = false;

  _LiveMessage? _slotMessage(MessageSlot slot) =>
      slot == MessageSlot.top ? _topMessage : _bottomMessage;

  void _setSlotMessage(MessageSlot slot, _LiveMessage? msg) {
    if (slot == MessageSlot.top) {
      _topMessage = msg;
    } else {
      _bottomMessage = msg;
    }
  }

  _MessageConfigWithDisplay? _pendingMessage(MessageSlot slot) =>
      slot == MessageSlot.top ? _pendingTop : _pendingBottom;

  void _setPendingMessage(MessageSlot slot, _MessageConfigWithDisplay? msg) {
    if (slot == MessageSlot.top) {
      _pendingTop = msg;
    } else {
      _pendingBottom = msg;
    }
  }

  /// Triggers the exit transition of the message in the slot.
  void _dismissSlot(MessageSlot slot) {
    final msg = _slotMessage(slot);
    if (msg != null && !msg.isDismissing) {
      msg.isDismissing = true;
      msg.dismiss();
    }
  }

  /// Main entrypoint to request showing a message.
  /// Resolves slot-level priority and queues updates asynchronously.
  void show({
    required OverlayState overlay,
    required MessageConfig config,
    required String displayMessage,
  }) {
    if (!overlay.mounted) return;

    final targetSlot = config.slot;
    final current = _slotMessage(targetSlot);
    final pending = _pendingMessage(targetSlot);

    // The threshold priority that must be equaled or beaten by the incoming message.
    // If a pending message exists, we must beat its priority, otherwise we compare to the active message.
    final activePriority = current?.config._priority ?? 0;
    final pendingPriority = pending?.config._priority ?? 0;
    final requiredPriority = activePriority > pendingPriority
        ? activePriority
        : pendingPriority;

    // Reject incoming messages with lower priority than active/pending messages.
    if (config._priority < requiredPriority) {
      return;
    }

    // Queue the incoming message as the next pending message.
    _setPendingMessage(
      targetSlot,
      _MessageConfigWithDisplay(config, displayMessage),
    );

    // Schedule the slot update at the end of the microtask.
    // This batches synchronous calls (e.g. showError followed by showSuccess in the same frame)
    // and ensures we only build the highest priority overlay.
    _scheduleSlotUpdate(overlay, targetSlot);
  }

  /// Registers a microtask callback to process slot transitions once synchronous operations finish.
  void _scheduleSlotUpdate(OverlayState overlay, MessageSlot slot) {
    if (slot == MessageSlot.top) {
      if (_topScheduled) return;
      _topScheduled = true;
      scheduleMicrotask(() {
        _topScheduled = false;
        _processSlot(overlay, slot);
      });
    } else {
      if (_bottomScheduled) return;
      _bottomScheduled = true;
      scheduleMicrotask(() {
        _bottomScheduled = false;
        _processSlot(overlay, slot);
      });
    }
  }

  /// Processes active/pending overlay transitions.
  void _processSlot(OverlayState overlay, MessageSlot slot) {
    if (!overlay.mounted) return;

    final current = _slotMessage(slot);
    final pending = _pendingMessage(slot);

    // Nothing queued to show.
    if (pending == null) return;

    // If an overlay is currently active, trigger its exit transition first.
    // The pending overlay will be built once onDismissed callback fires.
    if (current != null) {
      _dismissSlot(slot);
      return;
    }

    // Process insertion of the queued message.
    _setPendingMessage(slot, null);
    _insert(overlay, pending.config, pending.displayMessage, slot);
  }

  /// Performs the actual insertion of the message widget into the screen overlay tree.
  void _insert(
    OverlayState overlay,
    MessageConfig config,
    String displayMessage,
    MessageSlot slot,
  ) {
    late OverlayEntry entry;
    final key = GlobalKey<_AnimatedMessageOverlayState>();

    entry = OverlayEntry(
      builder: (_) => _AnimatedMessageOverlay(
        key: key,
        slot: slot,
        type: config.type,
        displayMessage: displayMessage,
        displayDuration: config.duration,
        actionLabel: config.actionLabel,
        onAction: config.onAction,
        onDismissed: () {
          if (entry.mounted) entry.remove();

          if (_slotMessage(slot)?.entry == entry) {
            _setSlotMessage(slot, null);
          }

          // Trigger processing of the next pending message once the current overlay has exited.
          _processSlot(overlay, slot);
        },
      ),
    );

    // Register overlay entry reference synchronously before mounting
    // to prevent frame race conditions.
    _setSlotMessage(slot, _LiveMessage(entry, null, config, slot));
    overlay.insert(entry);

    // Attach built state reference in post-frame callback once overlay widget is mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = key.currentState;
      // Ensure we only update state if this is still the active overlay for the slot
      if (state != null && _slotMessage(slot)?.entry == entry) {
        final currentLive = _slotMessage(slot)!;
        _setSlotMessage(
          slot,
          _LiveMessage(entry, state, config, slot)
            ..isDismissing = currentLive.isDismissing,
        );
      }
    });
  }
}

class MessageUtils {
  /// Displays a success message sliding up from the bottom (Snackbar-style, can include actions).
  static void showSuccess(
    BuildContext context,
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _showMessage(
      context,
      MessageConfig(
        message: message,
        type: MessageType.success,
        slot: MessageSlot.bottom,
        duration: duration ?? const Duration(seconds: 2),
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  /// Displays an error message sliding up from the bottom (Snackbar-style, can include actions).
  static void showError(
    BuildContext context,
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _showMessage(
      context,
      MessageConfig(
        message: message,
        type: MessageType.error,
        slot: MessageSlot.bottom,
        duration: duration ?? const Duration(seconds: 4),
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  /// Displays a warning message sliding up from the bottom (Snackbar-style, can include actions).
  static void showWarning(
    BuildContext context,
    String message, {
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    _showMessage(
      context,
      MessageConfig(
        message: message,
        type: MessageType.warning,
        slot: MessageSlot.bottom,
        duration: duration ?? const Duration(seconds: 4),
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  /// Displays a success toast sliding down from the top (purely informational/no actions).
  static void showSuccessToast(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showMessage(
      context,
      MessageConfig(
        message: message,
        type: MessageType.success,
        slot: MessageSlot.top,
        duration: duration ?? const Duration(seconds: 2),
      ),
    );
  }

  /// Displays an error toast sliding down from the top (purely informational/no actions).
  static void showErrorToast(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showMessage(
      context,
      MessageConfig(
        message: message,
        type: MessageType.error,
        slot: MessageSlot.top,
        duration: duration ?? const Duration(seconds: 4),
      ),
    );
  }

  /// Displays a warning toast sliding down from the top (purely informational/no actions).
  static void showWarningToast(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showMessage(
      context,
      MessageConfig(
        message: message,
        type: MessageType.warning,
        slot: MessageSlot.top,
        duration: duration ?? const Duration(seconds: 4),
      ),
    );
  }

  /// Looks up localized translation for the message key if it exists, and forwards to the manager.
  static void _showMessage(BuildContext context, MessageConfig config) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null || !overlay.mounted) return;

    final displayMessage = AppLocale.en.containsKey(config.message)
        ? config.message.getString(context)
        : config.message;

    _MessageManager.instance.show(
      overlay: overlay,
      config: config,
      displayMessage: displayMessage,
    );
  }
}

Map<String, Color> _getColors(MessageType type, BuildContext context) {
  switch (type) {
    case MessageType.success:
      return {
        'background': (context.isDark)
            ? AppColors.darkSuccess
            : AppColors.lightSuccess,
        'icon': Colors.white,
      };
    case MessageType.error:
      return {
        'background': (context.isDark)
            ? AppColors.darkError
            : AppColors.lightError,
        'icon': Colors.white,
      };
    case MessageType.warning:
      return {
        'background': (context.isDark)
            ? AppColors.darkWarning
            : AppColors.lightWarning,
        'icon': Colors.white,
      };
  }
}

IconData _getIcon(MessageType type) {
  switch (type) {
    case MessageType.success:
      return Icons.check_circle;
    case MessageType.error:
      return Icons.error;
    case MessageType.warning:
      return Icons.warning;
  }
}

extension MessageExtensions on BuildContext {
  void showSuccess(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? dur,
  }) {
    MessageUtils.showSuccess(
      this,
      message,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: dur,
    );
  }

  void showError(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? dur,
  }) {
    MessageUtils.showError(
      this,
      message,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: dur,
    );
  }

  void showWarning(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    Duration? dur,
  }) {
    MessageUtils.showWarning(
      this,
      message,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: dur,
    );
  }

  void showSuccessToast(String message) {
    MessageUtils.showSuccessToast(this, message);
  }

  void showErrorToast(String message) {
    MessageUtils.showErrorToast(this, message);
  }

  void showWarningToast(String message) {
    MessageUtils.showWarningToast(this, message);
  }
}
