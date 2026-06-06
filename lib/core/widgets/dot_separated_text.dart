import 'package:alconnect/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Joins [parts] with a small circle icon between each segment.
List<InlineSpan> dotSeparatedSpans({
  required TextStyle style,
  required List<String> parts,
  double dotSize = 5,
  double dotPadding = 6,
}) {
  if (parts.isEmpty) return const [];
  if (parts.length == 1) return [TextSpan(text: parts.first)];

  final dotColor = style.color ?? AppColors.textSecondary;
  final spans = <InlineSpan>[TextSpan(text: parts.first)];

  for (var i = 1; i < parts.length; i++) {
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: dotPadding),
          child: Icon(Icons.circle, size: dotSize, color: dotColor),
        ),
      ),
    );
    spans.add(TextSpan(text: parts[i]));
  }

  return spans;
}
