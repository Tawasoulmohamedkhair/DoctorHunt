import 'package:doctor_hunt/apps/features/patient/features/doctor_details/data/model/review_model.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/presentation/widgets/review_card.dart';
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class DoctorReviewsSection extends StatelessWidget {
  final List<ReviewModel> reviews;
  final int reviewsCount;

  const DoctorReviewsSection({
    super.key,
    required this.reviews,
    required this.reviewsCount,
  });

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(t.reviews, style: context.semiBold18grey),
            Text('$reviewsCount ${t.reviews}', style: context.regular14grey),
          ],
        ),
        SizedBox(height: context.h(16)),
        if (reviews.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: context.h(20)),
              child: Text(t.noReviewsYet, textAlign: TextAlign.center),
            ),
          )
        else
          ...reviews.map(
            (review) => Padding(
              padding: EdgeInsets.only(bottom: context.h(12)),
              child: ReviewCard(review: review),
            ),
          ),
      ],
    );
  }
}
