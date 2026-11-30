import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class ScheduleDayCard extends StatelessWidget {
  const ScheduleDayCard({
    super.key,
    required this.date,
    required this.state,
    required this.sourceRows,
    required this.isPublished,
    required this.isBusy,
    required this.weekdayLabel,
    required this.onAddWorkingDay,
    required this.onRemoveDraftDay,
    required this.onEditPublishedAvailability,
    required this.onDeletePublishedAvailability,
  });

  final DateTime date;
  final ScheduleState state;
  final List<ScheduleAvailabilityModel> sourceRows;
  final bool isPublished;
  final bool isBusy;
  final String weekdayLabel;

  final VoidCallback onAddWorkingDay;
  final ValueChanged<ScheduleAvailabilityModel> onRemoveDraftDay;
  final ValueChanged<ScheduleAvailabilityModel> onEditPublishedAvailability;
  final ValueChanged<ScheduleAvailabilityModel> onDeletePublishedAvailability;

  String _formatTime(String value) {
    final parts = value.split(':');

    if (parts.length < 2) return value;

    return '${parts[0].padLeft(2, '0')}:'
        '${parts[1].padLeft(2, '0')}';
  }

  String _shiftLabel(String shift, Translations t) {
    switch (shift) {
      case 'morning':
        return t.morning;
      case 'evening':
        return t.evening;
      default:
        return shift;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final dayRows = sourceRows
        .where((row) => DateUtils.isSameDay(row.workDate, date))
        .toList();

    final dayOfWeek = date.weekday % 7;

    final operatingHours = state.operatingHours.where((row) {
      return row.dayOfWeek == dayOfWeek && row.isOpen;
    }).toList();

    final isFriday = date.weekday == DateTime.friday;
    final isClosed = operatingHours.isEmpty;

    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDay = DateUtils.dateOnly(date);
    final isPastDate = selectedDay.isBefore(today);

    return Container(
      padding: EdgeInsets.all(context.w(12)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceGreenAlt),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: context.w(38),
                height: context.w(38),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isFriday ? AppColors.surfaceRed : AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${date.day}',
                  style: context.bold.copyWith(
                    color: isFriday ? AppColors.red : AppColors.successDark,
                  ),
                ),
              ),
              SizedBox(width: context.w(12)),
              Expanded(
                child: Text(
                  '$weekdayLabel${isClosed ? ' • ${t.closed}' : ''}',
                  style: context.semiBoldPx14.copyWith(
                    fontSize: context.sp(14),
                  ),
                ),
              ),
              if (dayRows.isNotEmpty)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 20,
                ),
            ],
          ),
          for (final row in dayRows)
            Padding(
              padding: EdgeInsets.only(top: context.h(8)),
              child: Row(
                children: [
                  Expanded(
                    child: _buildAvailabilityRow(
                      context,
                      row,
                      state.services,
                      t,
                    ),
                  ),
                  if (isPublished) ...[
                    IconButton(
                      tooltip: t.editPublishedAvailability,
                      onPressed: isBusy
                          ? null
                          : () => onEditPublishedAvailability(row),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.successDark,
                      ),
                    ),
                    IconButton(
                      tooltip: t.deletePublishedAvailabilityTitle,
                      onPressed: isBusy
                          ? null
                          : () => onDeletePublishedAvailability(row),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.red,
                      ),
                    ),
                  ] else
                    IconButton(
                      tooltip: t.removeFromDraft,
                      onPressed: isBusy ? null : () => onRemoveDraftDay(row),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.red,
                      ),
                    ),
                ],
              ),
            ),
          if (dayRows.isEmpty && !isClosed && !isPastDate)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: isBusy ? null : onAddWorkingDay,
                icon: const Icon(Icons.add),
                label: Text(t.addWorkingDay),
              ),
            ),
          if (dayRows.isEmpty && isClosed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                t.clinicClosed,
                style: context.regularPx12.copyWith(color: AppColors.black),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityRow(
    BuildContext context,
    ScheduleAvailabilityModel row,
    List<DoctorServiceModel> services,
    Translations t,
  ) {
    final matchingServices = services.where(
      (item) => item.medicalServiceId == row.medicalServiceId,
    );

    final serviceName = matchingServices.isEmpty
        ? t.medicalService
        : matchingServices.first.name;

    return Container(
      padding: EdgeInsets.all(context.w(10)),
      decoration: BoxDecoration(
        color: AppColors.borderunselected,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            row.shift == 'morning'
                ? Icons.wb_sunny_outlined
                : Icons.nights_stay,
            color: AppColors.successDark,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_shiftLabel(row.shift, t), style: context.semiBold),
                Text(
                  '${_formatTime(row.startTime)} – '
                  '${_formatTime(row.endTime)}',
                  style: context.regularPx12.copyWith(color: AppColors.black),
                ),
                Text(serviceName, style: context.regularPx12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
