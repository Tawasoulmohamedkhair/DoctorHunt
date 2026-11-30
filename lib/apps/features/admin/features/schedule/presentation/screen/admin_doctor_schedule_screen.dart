import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/add_working_day_dialog.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/edit_published_availability_dialog.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_content.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_draft_actions.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_month_selector.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminDoctorScheduleScreen extends StatefulWidget {
  const AdminDoctorScheduleScreen({super.key, required this.doctorId});

  final String doctorId;

  @override
  State<AdminDoctorScheduleScreen> createState() =>
      _AdminDoctorScheduleScreenState();
}

class _AdminDoctorScheduleScreenState extends State<AdminDoctorScheduleScreen> {
  late DateTime _selectedMonth;
  late DateTime _selectedDate;

  bool get _isBusy {
    final status = context.read<ScheduleCubit>().state.status;

    return status == ScheduleStatus.loading ||
        status == ScheduleStatus.saving ||
        status == ScheduleStatus.publishing ||
        status == ScheduleStatus.deleting;
  }

  @override
  void initState() {
    super.initState();
    _selectCurrentDate();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadMonth(_selectedMonth);
    });
  }

  void _selectCurrentDate() {
    final now = DateTime.now();

    _selectedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _loadMonth(DateTime month) {
    context.read<ScheduleCubit>().loadMonth(
      doctorId: widget.doctorId,
      month: month,
    );
  }

  Future<void> _changeMonth(int offset) async {
    if (_isBusy) return;

    final cubit = context.read<ScheduleCubit>();

    if (cubit.state.hasUnsavedChanges) {
      final shouldDiscard = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(t.unsavedChanges),
          content: Text(t.unsavedSchedulePrompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t.stay),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t.discard),
            ),
          ],
        ),
      );

      if (!mounted || shouldDiscard != true) return;
    }

    final month = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + offset,
      1,
    );

    setState(() {
      _selectedMonth = month;
      _selectedDate = month;
    });

    _loadMonth(month);
  }

  String _monthLabel(DateTime date) {
    final months = [
      t.january,
      t.february,
      t.march,
      t.april,
      t.may,
      t.june,
      t.july,
      t.august,
      t.september,
      t.october,
      t.november,
      t.december,
    ];

    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(dynamic value) {
    if (value == null) return '';

    final parts = value.toString().split(':');

    if (parts.length < 2) return value.toString();

    return '${parts[0].padLeft(2, '0')}:'
        '${parts[1].padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FBF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3FBF4),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          t.manageAvailability,
          style: context.boldPx20.copyWith(
            fontSize: context.sp(20),
            color: AppColors.textDeep,
          ),
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<ScheduleCubit, ScheduleState>(
          listener: _handleStateChange,
          builder: (context, state) {
            if (state.status == ScheduleStatus.initial ||
                state.status == ScheduleStatus.loading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.success),
              );
            }

            if (state.status == ScheduleStatus.failure &&
                state.services.isEmpty) {
              return _buildErrorState(state);
            }

            return _buildSchedule(state);
          },
        ),
      ),
    );
  }

  void _handleStateChange(BuildContext context, ScheduleState state) {
    if (state.status == ScheduleStatus.success) {
      _showMessage(t.scheduleOperationCompleted);
    }

    if (state.status == ScheduleStatus.failure && state.errorMessage != null) {
      _showMessage(state.errorMessage!);
    }
  }

  Widget _buildErrorState(ScheduleState state) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? t.unableToLoadSchedule,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _loadMonth(_selectedMonth),
              child: Text(t.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSchedule(ScheduleState state) {
    return Column(
      children: [
        ScheduleMonthSelector(
          monthLabel: _monthLabel(_selectedMonth),
          isBusy: _isBusy,
          onPrevious: () => _changeMonth(-1),
          onNext: () => _changeMonth(1),
        ),
        Expanded(child: _buildScheduleContent(state)),
        if (!state.isPublished)
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.w(16),
              context.h(8),
              context.w(16),
              context.h(12),
            ),
            child: ScheduleDraftActions(
              isSaving: state.status == ScheduleStatus.saving,
              isPublishing: state.status == ScheduleStatus.publishing,
              isBusy: _isBusy,
              canPublish:
                  state.isDraft &&
                  state.availability.isNotEmpty &&
                  !state.hasUnsavedChanges &&
                  !_isBusy,
              hasUnsavedChanges: state.hasUnsavedChanges,
              onSave: _saveDraft,
              onPublish: _publishSchedule,
            ),
          ),
      ],
    );
  }

  Widget _buildScheduleContent(ScheduleState state) {
    final isPublished = state.isPublished;
    final sourceRows = isPublished ? state.availability : state.draftRows;

    return ScheduleContent(
      selectedMonth: _selectedMonth,
      selectedDate: _selectedDate,
      monthLabel: _monthLabel(_selectedDate),
      weekdayLabel: _weekdayName(_selectedDate.weekday),
      state: state,
      sourceRows: sourceRows,
      isBusy: _isBusy,
      isPublished: isPublished,
      onDaySelected: (date) {
        setState(() => _selectedDate = date);
      },
      onAddWorkingDay: () => _addWorkingDay(_selectedDate),
      onRemoveDraftDay: _removeDraftDay,
      onEditPublishedAvailability: (row) {
        _editPublishedAvailability(row: row);
      },
      onDeletePublishedAvailability: (row) {
        _deletePublishedAvailability(row);
      },
    );
  }

  Future<void> _addWorkingDay(DateTime date) async {
    if (_isBusy) return;

    final cubit = context.read<ScheduleCubit>();
    final options = cubit.prepareAddAvailability(date);

    if (options == null) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AddWorkingDayDialog(
          date: date,
          services: options.services,
          availableShifts: options.shifts,
          weekdayName: _weekdayName,
          shiftLabel: _shiftLabel,
          formatTime: _formatTime,
        );
      },
    );

    if (!mounted || result == null) return;

    final wasPublished = cubit.state.isPublished;

    final added = await cubit.addAvailability(
      doctorId: widget.doctorId,
      date: date,
      result: result,
    );

    if (!mounted || !added) return;

    if (!wasPublished) {
      _showMessage(t.workingDayAddedSaveDraft);
    }
  }

  void _removeDraftDay(ScheduleAvailabilityModel row) {
    if (_isBusy) return;

    context.read<ScheduleCubit>().removeDraftRow(row);
  }

  Future<void> _saveDraft() async {
    await context.read<ScheduleCubit>().saveDraft(doctorId: widget.doctorId);
  }

  Future<void> _publishSchedule() async {
    await context.read<ScheduleCubit>().publishSchedule(
      doctorId: widget.doctorId,
      month: _selectedMonth,
    );
  }

  Future<void> _editPublishedAvailability({
    required ScheduleAvailabilityModel row,
  }) async {
    if (_isBusy) return;

    final cubit = context.read<ScheduleCubit>();
    final options = cubit.prepareEditAvailability(row);

    if (options == null) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return EditPublishedAvailabilityDialog(
          date: row.workDate,
          services: options.services,
          availableShifts: options.shifts,
          initialServiceId: options.selectedServiceId,
          initialShift: options.selectedShift,
          initialStartTime: _formatTime(row.startTime),
          initialEndTime: _formatTime(row.endTime),
          weekdayName: _weekdayName,
          shiftLabel: _shiftLabel,
          formatTime: _formatTime,
          onValidationError: _showMessage,
        );
      },
    );

    if (!mounted || result == null) return;

    await cubit.updateAvailability(
      doctorId: widget.doctorId,
      row: row,
      result: result,
    );
  }

  Future<void> _deletePublishedAvailability(
    ScheduleAvailabilityModel row,
  ) async {
    if (_isBusy) return;

    final availabilityId = row.id;

    if (availabilityId == null || availabilityId.isEmpty) {
      _showMessage(t.availabilityIdMissing);
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.deletePublishedAvailabilityTitle),
        content: Text(t.deletePublishedAvailabilityConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              t.deleteAction,
              style: const TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );

    if (!mounted || shouldDelete != true) return;

    await context.read<ScheduleCubit>().deletePublishedAvailability(
      doctorId: widget.doctorId,
      availabilityId: availabilityId,
    );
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

  String _weekdayName(int weekday) {
    final days = [
      t.monday,
      t.tuesday,
      t.wednesday,
      t.thursday,
      t.friday,
      t.saturday,
      t.sunday,
    ];

    return days[weekday - 1];
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
