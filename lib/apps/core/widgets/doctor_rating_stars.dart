import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:flutter/material.dart';

class DoctorRatingStars extends StatelessWidget {
  const DoctorRatingStars({
    super.key,
    required this.rating,
    this.mainAxisAlignment = MainAxisAlignment.start,
  });

  final double rating;
  final MainAxisAlignment mainAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final clampedRating = rating.clamp(0.0, 5.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      children: List.generate(5, (index) {
        final icon = index < clampedRating.floor()
            ? Icons.star
            : index < clampedRating
            ? Icons.star_half
            : Icons.star_border;

        return Icon(icon, color: AppColors.rating, size: context.sp(16));
      }),
    );
  }
}
