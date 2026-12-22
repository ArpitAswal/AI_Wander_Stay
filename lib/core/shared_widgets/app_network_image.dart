import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_assets.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';

/// App-wide reusable network image widget with consistent placeholder,
/// diagonal top-left-to-bottom-right loading shimmer, and error UI.
///
/// The parent controls sizing via [width], [height], or surrounding constraints;
/// [borderRadius] optionally clips all states uniformly.
class AppNetworkImage extends StatelessWidget {
  /// Creates an [AppNetworkImage].
  const AppNetworkImage({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderAsset = AppAssets.placeholderImage,
    this.errorIconSize = 36.0,
    super.key,
  });

  /// Remote image URL; empty/blank values display [placeholderAsset].
  final String url;

  /// Optional explicit width supplied by the parent layout.
  final double? width;

  /// Optional explicit height supplied by the parent layout.
  final double? height;

  /// Image box fit across loaded and placeholder states.
  final BoxFit fit;

  /// Optional clip radius applied uniformly to loading, loaded, and error UI.
  final BorderRadius? borderRadius;

  /// Bundled asset shown as the placeholder and beneath the loading shimmer.
  final String placeholderAsset;

  /// Icon size used inside the error fallback state.
  final double errorIconSize;

  @override
  Widget build(BuildContext context) {
    final String cleanUrl = url.trim();
    final Widget content = cleanUrl.isEmpty
        ? _PlaceholderAsset(
            assetPath: placeholderAsset,
            fit: fit,
          )
        : Image.network(
            cleanUrl,
            width: width,
            height: height,
            fit: fit,
            gaplessPlayback: true,
            loadingBuilder: (
              BuildContext context,
              Widget child,
              ImageChunkEvent? progress,
            ) {
              if (progress == null) return child;
              return _DiagonalShimmerPlaceholder(
                assetPath: placeholderAsset,
                fit: fit,
              );
            },
            errorBuilder: (_, __, ___) => _NetworkImageError(
              iconSize: errorIconSize,
            ),
          );

    final SizedBox sized = SizedBox(
      width: width,
      height: height,
      child: content,
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: sized,
      );
    }
    return sized;
  }
}

class _PlaceholderAsset extends StatelessWidget {
  const _PlaceholderAsset({
    required this.assetPath,
    required this.fit,
  });

  final String assetPath;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Image.asset(
        assetPath,
        fit: fit,
        errorBuilder: (_, __, ___) => Center(
          child: Icon(
            Icons.apartment_rounded,
            size: 36,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Renders the app placeholder image overlaid with a diagonal shimmer sweep
/// moving from top-left to bottom-right while the network image downloads.
class _DiagonalShimmerPlaceholder extends StatefulWidget {
  const _DiagonalShimmerPlaceholder({
    required this.assetPath,
    required this.fit,
  });

  final String assetPath;
  final BoxFit fit;

  @override
  State<_DiagonalShimmerPlaceholder> createState() =>
      _DiagonalShimmerPlaceholderState();
}

class _DiagonalShimmerPlaceholderState
    extends State<_DiagonalShimmerPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final Color baseTint =
        scheme.surfaceContainerHighest.withValues(alpha: 0.32);
    final Color highlight =
        scheme.surfaceContainerLowest.withValues(alpha: 0.55);

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        _PlaceholderAsset(
          assetPath: widget.assetPath,
          fit: widget.fit,
        ),
        if (reduceMotion)
          ColoredBox(color: baseTint)
        else
          AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext _, Widget? __) {
              // Sweep diagonal band cleanly from top-left (-1,-1) to
              // bottom-right (+1,+1).
              final double slide = (_controller.value * 2.4) - 1.2;
              return DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-1.0 + slide, -1.0 + slide),
                    end: Alignment(0.2 + slide, 0.2 + slide),
                    colors: <Color>[
                      baseTint,
                      highlight,
                      baseTint,
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _NetworkImageError extends StatelessWidget {
  const _NetworkImageError({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          size: iconSize,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
