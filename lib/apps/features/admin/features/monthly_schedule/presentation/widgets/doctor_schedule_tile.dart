import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

import '../../data/model/monthly_calendar_day.dart';

class DoctorScheduleTile extends StatelessWidget {
  const DoctorScheduleTile({
    required this.entry,
    required this.onTap,
    super.key,
  });

  final MonthlyCalendarDayEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final doctor = entry.doctor;
    final availability = entry.availability;
    final status = doctor.scheduleStatus;

    final isPublished = status == 'published';
    final isDraft = status == 'draft';

    final statusColor = isPublished
        ? AppColors.primaryDark
        : isDraft
        ? AppColors.yellow
        : Theme.of(context).colorScheme.outline;

    final statusLabel = isPublished
        ? t.published
        : isDraft
        ? t.draft
        : status ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 52,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.doctorName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_formatTime(availability.startTime)} - '
                      '${_formatTime(availability.endTime)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (statusLabel.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        statusLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(String value) {
    final parts = value.split(':');

    if (parts.length < 2) {
      return value;
    }

    return '${parts[0].padLeft(2, '0')}:'
        '${parts[1].padLeft(2, '0')}';
  }
}
