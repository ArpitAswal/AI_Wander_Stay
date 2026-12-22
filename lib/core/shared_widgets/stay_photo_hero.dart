import 'package:flutter/material.dart';
import 'package:wanderstay/core/constants/app_constants.dart';

/// Shared [Hero] wrapper using [MaterialRectArcTween] and smooth corner-radius
/// morphing (`AppConstants.cardRadius` -> `0`) so card-to-detail photo flights
/// look natural and legible.
class StayPhotoHero extends StatelessWidget {
  /// Creates a [StayPhotoHero].
  const StayPhotoHero({
    required this.heroTag,
    required this.child,
    super.key,
  });

  /// Scoped tag matching source card and destination detail header.
  final String? heroTag;

  /// Photo widget to animate.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final String? tag = heroTag;
    if (tag == null || tag.isEmpty) return child;
    return Hero(
      tag: tag,
      createRectTween: (Rect? begin, Rect? end) =>
          MaterialRectArcTween(begin: begin, end: end),
      flightShuttleBuilder: (
        BuildContext _,
        Animation<double> animation,
        HeroFlightDirection flightDirection,
        BuildContext fromHeroContext,
        BuildContext toHeroContext,
      ) {
        // Always fly the already-decoded source Hero child (Explore card on
        // push, Detail gallery on pop) so Image.network never flashes a
        // loading placeholder mid-flight.
        final Widget rawSource = fromHeroContext.widget;
        final Widget shuttleChild =
            rawSource is Hero ? rawSource.child : rawSource;
        return AnimatedBuilder(
          animation: animation,
          builder: (BuildContext _, Widget? __) {
            final double t = animation.value;
            // Card has all 4 corners rounded; detail gallery keeps top corners
            // rounded (`cardRadius`) and bottom corners sharp (`0`).
            final BorderRadius? radius = BorderRadius.lerp(
              BorderRadius.circular(AppConstants.cardRadius),
              const BorderRadius.vertical(
                top: Radius.circular(AppConstants.cardRadius),
              ),
              t,
            );
            return ClipRRect(
              borderRadius: radius ?? BorderRadius.zero,
              child: shuttleChild,
            );
          },
        );
      },
      child: child,
    );
  }
}
