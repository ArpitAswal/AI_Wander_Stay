import 'package:flutter/material.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

import '../../core/theme/app_colors.dart';

Widget leadingIconButton(BuildContext context) {
  bool isDark = context.isDark;

  return Align(
    alignment: Alignment.topLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: IconButton(
        onPressed: () {},
        icon: const Icon(Icons.arrow_back),
        style: IconButton.styleFrom(
          backgroundColor: isDark
              ? AppColors.glassBgDark
              : AppColors.glassBgLight,
          side: BorderSide(
            color: isDark
                ? AppColors.glassBorderDark
                : AppColors.glassBorderLight,
          ),
        ),
      ),
    ),
  );
}
