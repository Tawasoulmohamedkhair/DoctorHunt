import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class ScheduleInfoBanner extends StatelessWidget {
  const ScheduleInfoBanner({super.key, required this.isPublished});

  final bool isPublished;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.w(12)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.success, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isPublished
                  ? t.publishedScheduleProtected
                  : t.addWorkingDaysDraft,
              style: context.regularPx12.copyWith(
                fontSize: context.sp(12),
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
