import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../core/constants/app_dimens.dart';

/// A theme-adaptive reusable shimmer loading placeholder widget.
///
/// Can be used as a standalone shimmer item or as a list of copies of a skeleton child.
///
/// ### Example Usage:
///
/// ```dart
/// // Renders a vertical list of 3 skeleton items with standard gaps:
/// CustomShimmer(
///   itemCount: 3,
///   scrollDirection: Axis.vertical,
///   child: MyItemSkeletonWidget(),
/// )
///
/// // Renders a horizontal list of 5 items with custom separators:
/// CustomShimmer(
///   itemCount: 5,
///   scrollDirection: Axis.horizontal,
///   separator: SizedBox(width: 8),
///   child: MyItemSkeletonWidget(),
/// )
/// ```
class CustomShimmer extends StatelessWidget {
  /// The skeleton layout representation of the item to be shimmered.
  final Widget child;

  /// Number of skeleton items to show when rendering as a list.
  /// If set to 1, renders only a single shimmer item.
  final int itemCount;

  /// The scroll direction of the shimmer list (only applies when [itemCount] > 1).
  final Axis scrollDirection;

  /// Optional separator widget between items in the list.
  final Widget? separator;

  /// Custom padding around the shimmer content list.
  final EdgeInsetsGeometry? padding;

  /// The animation direction of the shimmer effect (defaults to left-to-right).
  final ShimmerDirection direction;

  /// Custom base (background) color for the shimmer.
  /// If not provided, it automatically adapts to the current theme (light vs dark).
  final Color? baseColor;

  /// Custom highlight (foreground/glare) color for the shimmer.
  /// If not provided, it automatically adapts to the current theme (light vs dark).
  final Color? highlightColor;

  /// The scroll physics of the shimmer list.
  final ScrollPhysics physics;

  /// Whether the ListView should shrink-wrap its contents.
  final bool shrinkWrap;

  /// An optional builder function to wrap each shimmer item.
  /// Use this to wrap the shimmer in static cards or containers, ensuring
  /// that the outer container itself does not shimmer, only its content.
  final Widget Function(BuildContext context, Widget shimmerChild)? itemWrapper;

  const CustomShimmer({
    super.key,
    required this.child,
    this.itemCount = 4,
    this.scrollDirection = Axis.vertical,
    this.separator,
    this.padding,
    this.direction = ShimmerDirection.ltr,
    this.baseColor,
    this.highlightColor,
    this.physics = const AlwaysScrollableScrollPhysics(),
    this.shrinkWrap = false,
    this.itemWrapper,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    // Adapting the background/base and highlight colors for both dark and light themes.
    final defaultBaseColor = isDark
        ? Colors.grey.shade800
        : Colors.grey.shade300;
    final defaultHighlightColor = isDark
        ? Colors.grey.shade700
        : Colors.grey.shade100;

    final resolvedBaseColor = baseColor ?? defaultBaseColor;
    final resolvedHighlightColor = highlightColor ?? defaultHighlightColor;

    // If itemWrapper is null, we can wrap the entire list in a single Shimmer
    // for optimal rendering performance and synchronized animation sweeps.
    if (itemWrapper == null) {
      final listWidget = itemCount <= 1
          ? child
          : ListView.separated(
              shrinkWrap: shrinkWrap,
              physics: physics,
              padding: padding,
              scrollDirection: scrollDirection,
              itemCount: itemCount,
              separatorBuilder: (context, index) =>
                  separator ?? const SizedBox(height: AppDimens.paddingSmall),
              itemBuilder: (context, index) => child,
            );

      return Shimmer.fromColors(
        baseColor: resolvedBaseColor,
        highlightColor: resolvedHighlightColor,
        direction: direction,
        child: listWidget,
      );
    }

    // If itemWrapper is provided, we wrap each item builder individually
    // so that the wrapper container (e.g. Card) remains solid and static.
    if (itemCount <= 1) {
      final shimmerChild = Shimmer.fromColors(
        baseColor: resolvedBaseColor,
        highlightColor: resolvedHighlightColor,
        direction: direction,
        child: child,
      );
      return itemWrapper!(context, shimmerChild);
    }

    return ListView.separated(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      scrollDirection: scrollDirection,
      itemCount: itemCount,
      separatorBuilder: (context, index) =>
          separator ?? const SizedBox(height: AppDimens.paddingSmall),
      itemBuilder: (context, index) {
        final shimmerChild = Shimmer.fromColors(
          baseColor: resolvedBaseColor,
          highlightColor: resolvedHighlightColor,
          direction: direction,
          child: child,
        );
        return itemWrapper!(context, shimmerChild);
      },
    );
  }
}
