import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_calendar.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_day_card.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_draft_actions.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_info_banner.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class ScheduleContent extends StatelessWidget {
  const ScheduleContent({
    super.key,
    required this.selectedMonth,
    required this.selectedDate,
    required this.monthLabel,
    required this.weekdayLabel,
    required this.state,
    required this.sourceRows,
    required this.isBusy,
    required this.isPublished,
    required this.isSaving,
    required this.isPublishing,
    required this.canPublish,
    required this.hasUnsavedChanges,
    required this.onDaySelected,
    required this.onAddWorkingDay,
    required this.onRemoveDraftDay,
    required this.onEditPublishedAvailability,
    required this.onSave,
    required this.onPublish,
  });

  final DateTime selectedMonth;
  final DateTime selectedDate;
  final String monthLabel;
  final String weekdayLabel;

  final ScheduleState state;
  final List<Map<String, dynamic>> sourceRows;

  final bool isBusy;
  final bool isPublished;
  final bool isSaving;
  final bool isPublishing;
  final bool canPublish;
  final bool hasUnsavedChanges;

  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onAddWorkingDay;
  final ValueChanged<Map<String, dynamic>> onRemoveDraftDay;
  final ValueChanged<Map<String, dynamic>> onEditPublishedAvailability;
  final VoidCallback onSave;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        context.w(16),
        context.h(4),
        context.w(16),
        context.h(20),
      ),
      children: [
        ScheduleInfoBanner(isPublished: isPublished),
        SizedBox(height: context.h(12)),
        ScheduleCalendar(
          selectedMonth: selectedMonth,
          selectedDate: selectedDate,
          state: state,
          sourceRows: sourceRows,
          isBusy: isBusy,
          onDaySelected: onDaySelected,
        ),
        SizedBox(height: context.h(16)),
        Text(
          '$weekdayLabel, ${selectedDate.day} $monthLabel',
          style: context.boldPx16.copyWith(
            fontSize: context.sp(16),
            color: AppColors.textDeep,
          ),
        ),
        SizedBox(height: context.h(10)),
        ScheduleDayCard(
          date: selectedDate,
          state: state,
          sourceRows: sourceRows,
          isPublished: isPublished,
          isBusy: isBusy,
          weekdayLabel: weekdayLabel,
          onAddWorkingDay: onAddWorkingDay,
          onRemoveDraftDay: onRemoveDraftDay,
          onEditPublishedAvailability: onEditPublishedAvailability,
        ),
        SizedBox(height: context.h(16)),
        if (!isPublished)
          ScheduleDraftActions(
            isSaving: isSaving,
            isPublishing: isPublishing,
            isBusy: isBusy,
            canPublish: canPublish,
            hasUnsavedChanges: hasUnsavedChanges,
            onSave: onSave,
            onPublish: onPublish,
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              t.publishedScheduleCannotSaveDraft,
              textAlign: TextAlign.center,
              style: context.regular.copyWith(color: AppColors.black),
            ),
          ),
      ],
    );
  }
}
