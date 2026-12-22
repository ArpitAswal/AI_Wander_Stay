import 'package:flutter/material.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_icon_resolver.dart';
import 'package:wanderstay/features/stay_detail/presentation/widgets/stay_detail_tonal_card.dart';

/// Borderless tonal card presenting cancellation, check-in, and property
/// policy notes with semantic leading icons.
class StayDetailPoliciesCard extends StatelessWidget {
  /// Creates a [StayDetailPoliciesCard].
  const StayDetailPoliciesCard({
    required this.policies,
    super.key,
  });

  /// Deduplicated policy and important-information strings.
  final List<String> policies;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final TextTheme textTheme = context.textTheme;

    return StayDetailTonalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < policies.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    StayDetailIconResolver.policyIcon(policies[i]),
                    size: 18,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    policies[i],
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurface,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
