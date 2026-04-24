import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.score,
    this.size = 20,
    this.color = Colors.amber,
    this.onChanged,
  });

  /// When `onChanged` is non-null, the widget is interactive and `score` is
  /// treated as the selected value (expects an integer 0–5). When null,
  /// fractional scores (e.g., 4.7) are rendered with a half-star.
  final double score;
  final double size;
  final Color color;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isInteractive = onChanged != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final position = index + 1;
        final IconData icon;
        if (isInteractive) {
          icon = position <= score ? Icons.star : Icons.star_border;
        } else {
          if (score >= position) {
            icon = Icons.star;
          } else if (score >= position - 0.5) {
            icon = Icons.star_half;
          } else {
            icon = Icons.star_border;
          }
        }
        final star = Icon(icon, color: color, size: size);
        if (!isInteractive) return star;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged!(position),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: star,
          ),
        );
      }),
    );
  }
}
