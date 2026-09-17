import 'dart:io';
import 'package:flutter/material.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_dimens.dart';
import '../../core/enums/app_enums.dart';
import '../models/image_view_model.dart';

class ImageView extends StatelessWidget {
  final ImageViewData image;

  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final Color? color;
  final FilterQuality filterQuality;
  final bool isAntiAlias;
  final BorderRadius? borderRadius;

  final Widget Function(BuildContext, Widget, int?, bool)? frameBuilder;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;
  final Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder;

  const ImageView({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.color,
    this.filterQuality = FilterQuality.medium,
    this.isAntiAlias = false,
    this.frameBuilder,
    this.errorBuilder,
    this.loadingBuilder,
    this.borderRadius,
  });

  Widget _loading(BuildContext c) =>
      loadingBuilder?.call(c, const SizedBox(), null) ??
      ImageBuilders.loading(c);

  Widget _error(BuildContext c) =>
      errorBuilder?.call(c, '', null) ?? ImageBuilders.error(c);

  Widget Function(BuildContext, Widget, int?, bool) _frame() =>
      frameBuilder ?? ImageBuilders.fadeFrame;

  @override
  Widget build(BuildContext context) {
    switch (image.source) {
      case AppImageSource.asset:
        return ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.zero,
          child: Image.asset(
            image.path!,
            width: width,
            height: height,
            fit: fit,
            alignment: alignment,
            color: color,
            filterQuality: filterQuality,
            isAntiAlias: isAntiAlias,
            frameBuilder: _frame(),
            errorBuilder: (c, e, s) => _error(c),
          ),
        );

      case AppImageSource.network:
        return Image.network(
          image.path!,
          headers: image.headers,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          color: color,
          filterQuality: filterQuality,
          isAntiAlias: isAntiAlias,
          frameBuilder: _frame(),
          errorBuilder: (c, e, s) => _error(c),
          loadingBuilder: (c, child, progress) {
            // If progress is null, the image has loaded successfully — return the image child.
            if (progress == null) return child;
            // Otherwise, display the custom loading spinner
            return _loading(c);
          },
        );

      case AppImageSource.file:
        return Image.file(
          File(image.path!),
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          color: color,
          filterQuality: filterQuality,
          isAntiAlias: isAntiAlias,
          frameBuilder: _frame(),
          errorBuilder: (c, e, s) => _error(c),
        );

      case AppImageSource.memory:
        return Image.memory(
          image.bytes!,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          color: color,
          filterQuality: filterQuality,
          isAntiAlias: isAntiAlias,
          frameBuilder: _frame(),
          errorBuilder: (c, e, s) => _error(c),
        );
    }
  }
}

class ImageBuilders {
  /// Renders a placeholder card containing the app logo.
  static Widget placeholder(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surfaceContainer,
      alignment: Alignment.center,
      child: Image.asset(
        AppAssets.placeholder,
        width: context.screenHeight * 0.15,
        height: context.screenHeight * 0.15,
        fit: BoxFit.contain,
        color: theme.colorScheme.primary,
      ),
    );
  }

  /// Renders a high-fidelity threeArchedCircle spinner from the loading_animation_widget package.
  static Widget loading(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: LoadingAnimationWidget.threeArchedCircle(
        color: theme.colorScheme.primary,
        size: 28,
      ),
    );
  }

  /// Renders a fallback card with the Icons.hotel fallback icon.
  static Widget error(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const Icon(Icons.hotel, size: AppDimens.iconSizeAvatar),
    );
  }

  static Widget fadeFrame(
    BuildContext context,
    Widget child,
    int? frame,
    bool wasSynchronouslyLoaded,
  ) {
    // If the image is loaded synchronously (like asset images), show it immediately.
    if (wasSynchronouslyLoaded) return child;

    final isLoaded = frame != null;
    return Stack(
      children: [
        // Display the app logo placeholder while the image frame is loading/decoding.
        if (!isLoaded) Positioned.fill(child: placeholder(context)),
        // Smoothly fade in the actual image once it is ready.
        AnimatedOpacity(
          opacity: isLoaded ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 250),
          child: child,
        ),
      ],
    );
  }
}
