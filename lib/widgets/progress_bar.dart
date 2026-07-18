import 'package:flutter/material.dart';

// value should be between 0.0 and 1.0
class LabeledProgressBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool showPercentText;

  const LabeledProgressBar({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.showPercentText = true,
  });

  @override
  Widget build(BuildContext context) {
    final percentText = '${(value * 100).clamp(0, 100).toStringAsFixed(0)}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(label,
                  style: Theme.of(context).textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis),
            ),
            if (showPercentText)
              Text(percentText,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            minHeight: 8,
            backgroundColor: color.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
