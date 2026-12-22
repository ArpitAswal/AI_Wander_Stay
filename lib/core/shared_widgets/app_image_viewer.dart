import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/shared_widgets/app_network_image.dart';

/// Full-screen dark modal photo lightbox supporting pinch-to-zoom, pan,
/// double-tap zoom, and horizontal gallery swiping via [InteractiveViewer] and
/// [PageView].
abstract final class AppImageViewer {
  /// Opens the interactive viewer starting at [initialIndex].
  static Future<void> show(
    BuildContext context, {
    required List<String> imageUrls,
    int initialIndex = 0,
    String Function(int current, int total)? counterLabelBuilder,
  }) {
    if (imageUrls.isEmpty) return Future<void>.value();
    final int clampedIndex = initialIndex.clamp(0, imageUrls.length - 1);

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (BuildContext dialogContext, _, __) {
        return _FullScreenImageViewerDialog(
          imageUrls: imageUrls,
          initialIndex: clampedIndex,
          counterLabelBuilder: counterLabelBuilder,
        );
      },
      transitionBuilder: (
        BuildContext _,
        Animation<double> animation,
        Animation<double> __,
        Widget child,
      ) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}

class _FullScreenImageViewerDialog extends StatefulWidget {
  const _FullScreenImageViewerDialog({
    required this.imageUrls,
    required this.initialIndex,
    this.counterLabelBuilder,
  });

  final List<String> imageUrls;
  final int initialIndex;
  final String Function(int current, int total)? counterLabelBuilder;

  @override
  State<_FullScreenImageViewerDialog> createState() =>
      _FullScreenImageViewerDialogState();
}

class _FullScreenImageViewerDialogState
    extends State<_FullScreenImageViewerDialog> {
  late final PageController _pageController;
  late final ValueNotifier<int> _indexNotifier;
  late final List<TransformationController> _transformControllers;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
    _indexNotifier = ValueNotifier<int>(widget.initialIndex);
    _transformControllers = List<TransformationController>.generate(
      widget.imageUrls.length,
      (_) => TransformationController(),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _indexNotifier.dispose();
    for (final TransformationController controller in _transformControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggleDoubleTapZoom(int index) {
    final TransformationController controller = _transformControllers[index];
    if (controller.value != Matrix4.identity()) {
      controller.value = Matrix4.identity();
    } else {
      controller.value = Matrix4.diagonal3Values(2.2, 2.2, 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            PageView.builder(
              controller: _pageController,
              itemCount: widget.imageUrls.length,
              onPageChanged: (int index) => _indexNotifier.value = index,
              itemBuilder: (BuildContext context, int index) {
                return GestureDetector(
                  onDoubleTap: () => _toggleDoubleTapZoom(index),
                  child: SizedBox.expand(
                    child: InteractiveViewer(
                      transformationController: _transformControllers[index],
                      minScale: 1.0,
                      maxScale: 4.0,
                      clipBehavior: Clip.none,
                      child: Center(
                        child: AppNetworkImage(
                          url: widget.imageUrls[index],
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorIconSize: 56,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Top bar: counter badge on start, accessible 48dp close button on end.
            Positioned(
              top: AppConstants.itemSpacing,
              left: AppConstants.sectionSpacing,
              right: AppConstants.itemSpacing,
              child: Row(
                children: <Widget>[
                  if (widget.imageUrls.length > 1)
                    ValueListenableBuilder<int>(
                      valueListenable: _indexNotifier,
                      builder: (BuildContext _, int current, Widget? __) {
                        final String label = widget.counterLabelBuilder?.call(
                              current + 1,
                              widget.imageUrls.length,
                            ) ??
                            '${current + 1} / ${widget.imageUrls.length}';
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        );
                      },
                    )
                  else
                    const SizedBox.shrink(),
                  const Spacer(),
                  Semantics(
                    button: true,
                    label: MaterialLocalizations.of(context).closeButtonTooltip,
                    child: Tooltip(
                      message:
                          MaterialLocalizations.of(context).closeButtonTooltip,
                      child: InkResponse(
                        onTap: () => Navigator.of(context).pop(),
                        radius: 24,
                        child: SizedBox(
                          width: AppConstants.minTapTargetSize,
                          height: AppConstants.minTapTargetSize,
                          child: Center(
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.20),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
