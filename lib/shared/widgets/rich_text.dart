
import 'package:flutter/material.dart';
import 'package:wander_stay/core/extensions/media_query_extension.dart';

Widget richTextWidget (BuildContext context,
{TextStyle? defaultTextStyle,
    List<TextSpan>? textSpans}){
  return  RichText(
    text: TextSpan(
      // Default text style for the entire block
      style: defaultTextStyle ?? context.textTheme.bodyLarge,
      children: textSpans?.map((span) => span).toList() ?? []
    ),
  );
}