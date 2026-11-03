import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/cubit/monthly_schedule_state.dart';
import 'package:doctor_hunt/apps/router/app_routers.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class MonthlyScheduleScreen extends StatelessWidget {
  const MonthlyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.monthlySchedule)),
      body: BlocBuilder<MonthlyScheduleCubit, MonthlyScheduleState>(
        builder: (context, state) {
          if (state.status == MonthlyScheduleStatus.initial ||
              (state.status == MonthlyScheduleStatus.loading &&
                  state.doctors.isEmpty)) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == MonthlyScheduleStatus.failure &&
              state.doctors.isEmpty) {
            return _ErrorView(
              onRetry: () {
                context.read<MonthlyScheduleCubit>().retry();
              },
            );
          }

          final month = state.selectedMonth ?? DateTime.now();
          final days = _buildCalendarDays(state.doctors, month);

          return Column(
            children: [
              _MonthSelector(
                month: month,
                isLoading: state.status == MonthlyScheduleStatus.loading,
                onPrevious: () {
                  context.read<MonthlyScheduleCubit>().previousMonth();
                },
                onNext: () {
                  context.read<MonthlyScheduleCubit>().nextMonth();
                },
              ),
              if (state.status == MonthlyScheduleStatus.loading)
                const LinearProgressIndicator(),
              if (state.status == MonthlyScheduleStatus.failure)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    t.unableToLoadMonthlySchedule,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const _ScheduleLegend(),
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () {
                    return context.read<MonthlyScheduleCubit>().retry();
                  },
                  child: _CalendarGrid(
                    month: month,
                    days: days,
                    onDayTap: (day) {
                      _showDayDetails(context, day);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<_CalendarDay> _buildCalendarDays(
    List<MonthlyDoctorSchedule> doctors,
    DateTime month,
  ) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final groupedDays = <String, List<_DayEntry>>{};

    for (final doctor in doctors) {
      for (final availability in doctor.availability) {
        final dateKey = _dateKey(availability['work_date']);

        if (dateKey == null) continue;

        final date = DateTime.tryParse(dateKey);

        if (date == null ||
            date.year != month.year ||
            date.month != month.month) {
          continue;
        }

        groupedDays
            .putIfAbsent(dateKey, () => [])
            .add(_DayEntry(doctor: doctor, availability: availability));
      }
    }

    return List.generate(daysInMonth, (index) {
      final date = DateTime(month.year, month.month, index + 1);

      final key = _dateKey(date)!;

      return _CalendarDay(date: date, entries: groupedDays[key] ?? const []);
    });
  }

  void _showDayDetails(BuildContext screenContext, _CalendarDay day) {
    if (day.entries.isEmpty) return;

    final locale = Localizations.localeOf(screenContext).toString();

    final dateLabel = DateFormat('EEEE, d MMMM yyyy', locale).format(day.date);

    showModalBottomSheet<void>(
      context: screenContext,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateLabel,
                style: Theme.of(
                  screenContext,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: day.entries.length,
                  separatorBuilder: (_, _) {
                    return const Divider(height: 1);
                  },
                  itemBuilder: (context, index) {
                    final entry = day.entries[index];

                    return _DoctorScheduleTile(
                      entry: entry,
                      onTap: () {
                        Navigator.of(sheetContext).pop();

                        AdminDoctorScheduleRoute(
                          doctorId: entry.doctor.doctorId,
                        ).push(screenContext);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CalendarDay {
  const _CalendarDay({required this.date, required this.entries});

  final DateTime date;
  final List<_DayEntry> entries;
}

class _DayEntry {
  const _DayEntry({required this.doctor, required this.availability});

  final MonthlyDoctorSchedule doctor;
  final Map<String, dynamic> availability;
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.days,
    required this.onDayTap,
  });

  final DateTime month;
  final List<_CalendarDay> days;
  final ValueChanged<_CalendarDay> onDayTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();

    // Sunday is the first day of the week.
    final firstWeekdayOffset = DateTime(month.year, month.month, 1).weekday % 7;

    final totalCells = firstWeekdayOffset + days.length;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: List.generate(7, (index) {
              final weekday = DateTime(2026, 1, 4 + index);

              return Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      DateFormat('EEEEE', locale).format(weekday),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cellHeight = constraints.maxHeight / rowCount;

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                physics: const AlwaysScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisExtent: cellHeight,
                  crossAxisSpacing: 3,
                  mainAxisSpacing: 3,
                ),
                itemCount: totalCells,
                itemBuilder: (context, index) {
                  final dayIndex = index - firstWeekdayOffset;

                  if (dayIndex < 0 || dayIndex >= days.length) {
                    return const SizedBox.shrink();
                  }

                  final day = days[dayIndex];

                  return _CalendarDayCell(day: day, onTap: () => onDayTap(day));
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({required this.day, required this.onTap});

  final _CalendarDay day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasSchedule = day.entries.isNotEmpty;

    final hasPublished = day.entries.any((entry) => entry.doctor.isPublished);

    final hasDraft = day.entries.any((entry) => entry.doctor.isDraft);

    final borderColor = hasSchedule
        ? colorScheme.primary.withValues(alpha: 0.35)
        : colorScheme.outlineVariant.withValues(alpha: 0.5);

    return Material(
      color: hasSchedule
          ? colorScheme.primaryContainer.withValues(alpha: 0.16)
          : colorScheme.surface,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: hasSchedule ? onTap : null,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Text(
                '${day.date.day}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: hasSchedule ? FontWeight.bold : FontWeight.normal,
                  color: hasSchedule
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              if (hasSchedule) ...[
                const Spacer(),
                if (hasPublished) const _StatusDot(color: Colors.green),
                if (hasDraft) const _StatusDot(color: Colors.orange),
                const SizedBox(height: 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${day.entries.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.event_available_outlined,
                  size: 13,
                  color: colorScheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _DoctorScheduleTile extends StatelessWidget {
  const _DoctorScheduleTile({required this.entry, required this.onTap});

  final _DayEntry entry;
  final VoidCallback onTap;

  String _formatTime(dynamic value) {
    if (value == null) return '--:--';

    final time = value.toString();

    return time.length >= 5 ? time.substring(0, 5) : time;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final doctor = entry.doctor;
    final availability = entry.availability;

    final statusColor = doctor.isPublished ? Colors.green : Colors.orange;

    final statusLabel = doctor.isPublished ? t.published : t.draft;

    final start = _formatTime(availability['start_time']);
    final end = _formatTime(availability['end_time']);
    final shift = availability['shift']?.toString();

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Container(
        width: 4,
        height: 44,
        decoration: BoxDecoration(
          color: statusColor,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      title: Text(
        doctor.doctorName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Row(
          children: [
            Icon(
              Icons.access_time,
              size: 14,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text('$start - $end'),
            if (shift != null && shift.isNotEmpty) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  shift,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          statusLabel,
          style: theme.textTheme.labelSmall?.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({
    required this.month,
    required this.isLoading,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final bool isLoading;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();

    final monthLabel = DateFormat('MMMM yyyy', locale).format(month);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                tooltip: t.previousMonth,
                onPressed: isLoading ? null : onPrevious,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: t.nextMonth,
                onPressed: isLoading ? null : onNext,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleLegend extends StatelessWidget {
  const _ScheduleLegend();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          _LegendItem(color: Colors.green, label: t.published),
          _LegendItem(color: Colors.orange, label: t.draft),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

String? _dateKey(dynamic value) {
  if (value == null) return null;

  final date = value.toString();

  if (date.length < 10) return null;

  return date.substring(0, 10);
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(t.unableToLoadMonthlySchedule, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(t.retry),
            ),
          ],
        ),
      ),
    );
  }
}
