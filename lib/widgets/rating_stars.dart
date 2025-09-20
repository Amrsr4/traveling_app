import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RatingStars extends StatelessWidget {
  final double rating; // ✅ supports half-stars
  final ValueChanged<double> onRatingChanged;
  final double size;
  final bool allowHalfRating;

  const RatingStars({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.size = 36,
    this.allowHalfRating = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final isFull = starValue <= rating;
        final isHalf = allowHalfRating && rating > index && rating < starValue;

        return GestureDetector(
          onTapDown: (details) {
            HapticFeedback.lightImpact();

            if (allowHalfRating) {
              final box = context.findRenderObject() as RenderBox;
              final localPos = box.globalToLocal(details.globalPosition);
              final half = localPos.dx < size / 2;
              onRatingChanged(half ? index + 0.5 : starValue.toDouble());
            } else {
              onRatingChanged(starValue.toDouble());
            }
          },
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 250),
            tween: Tween(begin: 0.9, end: 1.0),
            curve: Curves.elasticOut,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: isFull || isHalf
                        ? [Colors.amber, Colors.orangeAccent]
                        : [Colors.grey.shade400, Colors.grey.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: Icon(
                    isHalf ? Icons.star_half : Icons.star,
                    color: Colors.white,
                    size: size,
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
