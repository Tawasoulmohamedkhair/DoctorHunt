import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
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
  });

  final DateTime date;
  final ScheduleState state;
  final List<Map<String, dynamic>> sourceRows;
  final bool isPublished;
  final bool isBusy;
  final String weekdayLabel;

  final VoidCallback onAddWorkingDay;
  final ValueChanged<Map<String, dynamic>> onRemoveDraftDay;
  final ValueChanged<Map<String, dynamic>> onEditPublishedAvailability;

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _formatTime(dynamic value) {
    if (value == null) return '';

    final parts = value.toString().split(':');

    if (parts.length < 2) return value.toString();

    return '${parts[0].padLeft(2, '0')}:'
        '${parts[1].padLeft(2, '0')}';
  }

  String _shiftLabel(String shift) {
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
    final dateKey = _formatDate(date);

    final dayRows = sourceRows.where((row) {
      return row['work_date']?.toString().startsWith(dateKey) ?? false;
    }).toList();

    final dayOfWeek = date.weekday % 7;

    final operatingHours = state.operatingHours.where((row) {
      return row.dayOfWeek == dayOfWeek && row.isOpen;
    }).toList();

    final isFriday = date.weekday == DateTime.friday;
    final isClosed = operatingHours.isEmpty;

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
                  color: isFriday
                      ? AppColors.surfaceRed
                      : const Color(0xFFE5F8EF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${date.day}',
                  style: context.bold.copyWith(
                    color: isFriday ? Colors.red : AppColors.successDark,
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
                    ),
                  ),
                  if (isPublished)
                    IconButton(
                      tooltip: t.editPublishedAvailability,
                      onPressed: isBusy
                          ? null
                          : () => onEditPublishedAvailability(row),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.successDark,
                      ),
                    )
                  else
                    IconButton(
                      tooltip: t.removeFromDraft,
                      onPressed: isBusy
                          ? null
                          : () => onRemoveDraftDay(row),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                    ),
                ],
              ),
            ),
          if (dayRows.isEmpty && !isClosed)
            Align(
              alignment: Alignment.centerRight,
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
                style: context.regularPx12.copyWith(
                  color: AppColors.black,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityRow(
    BuildContext context,
    Map<String, dynamic> row,
    List<DoctorServiceModel> services,
  ) {
    final shift = row['shift']?.toString() ?? '';
    final startTime = _formatTime(row['start_time']);
    final endTime = _formatTime(row['end_time']);
    final serviceId = row['medical_service_id']?.toString() ?? '';

    final matchingServices = services.where(
      (item) => item.medicalServiceId == serviceId,
    );

    final serviceName = matchingServices.isEmpty
        ? 'Medical service'
        : matchingServices.first.name;

    return Container(
      padding: EdgeInsets.all(context.w(10)),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBF8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            shift == 'morning'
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
                Text(_shiftLabel(shift), style: context.semiBold),
                Text(
                  '$startTime – $endTime',
                  style: context.regularPx12.copyWith(
                    color: AppColors.black,
                  ),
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