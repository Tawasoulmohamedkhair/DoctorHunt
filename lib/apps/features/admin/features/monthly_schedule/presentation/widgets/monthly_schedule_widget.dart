import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/core/helper/app_error_localization.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_calendar_builder.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

import '../../data/model/monthly_doctor_schedule.dart';
import 'month_selector.dart';
import 'monthly_calendar_grid.dart';
import 'monthly_schedule_error_view.dart';
import 'schedule_legend.dart';

class MonthlyScheduleContent extends StatelessWidget {
  const MonthlyScheduleContent({
    required this.month,
    required this.doctors,
    required this.isLoading,
    required this.hasError,
    required this.errorCode,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onRetry,
    super.key,
  });

  final DateTime month;
  final List<MonthlyDoctorSchedule> doctors;
  final bool isLoading;
  final bool hasError;
  final AppErrorCode? errorCode;

  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    if (hasError && doctors.isEmpty) {
      return MonthlyScheduleErrorView(onRetry: onRetry);
    }

    if (isLoading && doctors.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final calendarDays = MonthlyCalendarBuilder.build(
      doctors: doctors,
      month: month,
    );

    return Column(
      children: [
        MonthSelector(
          month: month,
          isLoading: isLoading,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        if (isLoading) const LinearProgressIndicator(),
        if (hasError && doctors.isNotEmpty)
          _MonthlyScheduleErrorBanner(
            message: _resolveErrorMessage(context, errorCode),
          ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: ScheduleLegend(),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRetry,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              child: MonthlyCalendarGrid(month: month, days: calendarDays),
            ),
          ),
        ),
      ],
    );
  }

  String _resolveErrorMessage(BuildContext context, AppErrorCode? code) {
    if (code == null) {
      return t.unableToLoadMonthlySchedule;
    }

    return localizeAppError(context, code);
  }
}

class _MonthlyScheduleErrorBanner extends StatelessWidget {
  const _MonthlyScheduleErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
