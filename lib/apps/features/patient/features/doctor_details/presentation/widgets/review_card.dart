import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/patient/features/doctor_details/data/model/review_model.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReviewCard extends StatelessWidget {
  final ReviewModel review;

  const ReviewCard({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final patientName = review.patientName?.trim();
    final displayName = patientName == null || patientName.isEmpty
        ? t.patient
        : patientName;

    final comment = review.comment?.trim();
    final displayComment = comment == null || comment.isEmpty
        ? t.noWrittenReview
        : comment;

    final initial = displayName.characters.first.toUpperCase();

    final avatarUrl = review.patientAvatarUrl?.trim();

    return Container(
      padding: EdgeInsets.all(context.r(14)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(context.r(12)),
        border: Border.all(color: AppColors.grey.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: context.r(22),
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty
                    ? NetworkImage(avatarUrl)
                    : null,
                child: avatarUrl == null || avatarUrl.isEmpty
                    ? Text(initial, style: context.semiBold16primary)
                    : null,
              ),
              SizedBox(width: context.w(10)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: context.semiBold14black),
                    if (review.createdAt != null)
                      Text(
                        DateFormat.yMMMd(
                          Localizations.localeOf(context).toString(),
                        ).format(review.createdAt!.toLocal()),
                        style: context.regular12textSub,
                      ),
                  ],
                ),
              ),
              Row(
                children: [
                  Icon(
                    Icons.star,
                    color: AppColors.rating,
                    size: context.sp(16),
                  ),
                  SizedBox(width: context.w(4)),
                  Text(
                    review.rating.toStringAsFixed(1),
                    style: context.semiBold16rating,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: context.h(12)),
          Text(displayComment, style: context.regular14black),
        ],
      ),
    );
  }
}
