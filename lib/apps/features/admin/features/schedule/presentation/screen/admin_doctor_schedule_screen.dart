import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/add_working_day_dialog.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/edit_published_availability_dialog.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_content.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_month_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';

class AdminDoctorScheduleScreen extends StatefulWidget {
  const AdminDoctorScheduleScreen({super.key, required this.doctorId});

  final String doctorId;

  @override
  State<AdminDoctorScheduleScreen> createState() =>
      _AdminDoctorScheduleScreenState();
}

class _AdminDoctorScheduleScreenState
    extends State<AdminDoctorScheduleScreen> {
  late DateTime _selectedMonth;
  late DateTime _selectedDate;

  final List<Map<String, dynamic>> _draftRows = [];

  bool _draftInitialized = false;
  bool _hasUnsavedChanges = false;

  bool get _isBusy {
    final status = context.read<ScheduleCubit>().state.status;

    return status == ScheduleStatus.saving ||
        status == ScheduleStatus.publishing ||
        status == ScheduleStatus.loading;
  }

  @override
  void initState() {
    super.initState();
    _selectCurrentDate();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadMonth(_selectedMonth);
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

    if (_hasUnsavedChanges) {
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
      _draftRows.clear();
      _draftInitialized = false;
      _hasUnsavedChanges = false;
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

  // Convert typed models to maps for the existing UI widgets and dialogs.

  Map<String, dynamic> _availabilityToMap(
    ScheduleAvailabilityModel row,
  ) {
    return {
      'id': row.id,
      'schedule_id': row.scheduleId,
      'doctor_id': row.doctorId,
      'medical_service_id': row.medicalServiceId,
      'work_date': row.workDate.toString(),
      'shift': row.shift,
      'start_time': row.startTime,
      'end_time': row.endTime,
      'slot_duration_minutes': row.slotDurationMinutes,
    };
  }

  Map<String, dynamic> _serviceToMap(DoctorServiceModel service) {
    return {
      'medical_service_id': service.medicalServiceId,
      'medical_services': {
        'name': service.name,
        'is_active': service.isActive,
      },
    };
  }

  Map<String, dynamic> _operatingHourToMap(
    ClinicOperatingHoursModel row,
  ) {
    return {
      'day_of_week': row.dayOfWeek,
      'shift': row.shift,
      'start_time': row.startTime,
      'end_time': row.endTime,
      'is_open': row.isOpen,
    };
  }

  List<Map<String, dynamic>> _availabilityRows(
    List<ScheduleAvailabilityModel> rows,
  ) {
    return rows.map(_availabilityToMap).toList();
  }

  List<Map<String, dynamic>> _serviceRows(
    List<DoctorServiceModel> services,
  ) {
    return services.map(_serviceToMap).toList();
  }

  void _syncDraft(ScheduleState state) {
    if (_draftInitialized) return;
    _replaceDraftRows(state.availability);
  }

  void _replaceDraftRows(List<ScheduleAvailabilityModel> rows) {
    _draftRows
      ..clear()
      ..addAll(_availabilityRows(rows));

    _draftInitialized = true;
    _hasUnsavedChanges = false;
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
          listener: (context, state) {
            if (state.status == ScheduleStatus.loaded) {
              _syncDraft(state);
            }

            if (state.status == ScheduleStatus.success) {
              setState(() {
                _replaceDraftRows(state.availability);
              });

              _showMessage(t.scheduleOperationCompleted);
            }

            if (state.status == ScheduleStatus.failure &&
                state.errorMessage != null) {
              _showMessage(state.errorMessage!);
            }
          },
          builder: (context, state) {
            if (state.status == ScheduleStatus.initial ||
                state.status == ScheduleStatus.loading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.success,
                ),
              );
            }

            if (state.status == ScheduleStatus.failure &&
                state.services.isEmpty) {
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

            return Column(
              children: [
                ScheduleMonthSelector(
                  monthLabel: _monthLabel(_selectedMonth),
                  isBusy: _isBusy,
                  onPrevious: () => _changeMonth(-1),
                  onNext: () => _changeMonth(1),
                ),
                Expanded(child: _buildScheduleContent(state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildScheduleContent(ScheduleState state) {
    final isPublished = state.isPublished;

    final sourceRows = isPublished
        ? _availabilityRows(state.availability)
        : _draftRows;

    return ScheduleContent(
      selectedMonth: _selectedMonth,
      selectedDate: _selectedDate,
      monthLabel: _monthLabel(_selectedDate),
      weekdayLabel: _weekdayName(_selectedDate.weekday),
      state: state,
      sourceRows: sourceRows,
      isBusy: _isBusy,
      isPublished: isPublished,
      isSaving: state.status == ScheduleStatus.saving,
      isPublishing: state.status == ScheduleStatus.publishing,
      canPublish: state.isDraft &&
          state.availability.isNotEmpty &&
          !_hasUnsavedChanges &&
          !_isBusy,
      hasUnsavedChanges: _hasUnsavedChanges,
      onDaySelected: (date) {
        setState(() {
          _selectedDate = date;
        });
      },
      onAddWorkingDay: () => _addWorkingDay(_selectedDate, state),
      onRemoveDraftDay: _removeDraftDay,
      onEditPublishedAvailability: (row) {
        _editPublishedAvailability(
          date: _selectedDate,
          row: row,
          state: state,
        );
      },
      onSave: () => _saveDraft(state),
      onPublish: () {
        context.read<ScheduleCubit>().publishSchedule(
              doctorId: widget.doctorId,
              month: _selectedMonth,
            );
      },
    );
  }

  Future<void> _addWorkingDay(DateTime date, ScheduleState state) async {
    if (_isBusy) return;

    final isPublished = state.isPublished;
    final dateKey = _formatDate(date);

    final sourceRows = isPublished
        ? _availabilityRows(state.availability)
        : _draftRows;

    if (sourceRows.any(
      (row) => row['work_date']?.toString().startsWith(dateKey) ?? false,
    )) {
      _showMessage(t.aShiftAlreadyExistsForDate);
      return;
    }

    final dayOfWeek = date.weekday % 7;

    final availableShifts = state.operatingHours
        .where((row) => row.dayOfWeek == dayOfWeek && row.isOpen)
        .map(_operatingHourToMap)
        .toList();

    if (availableShifts.isEmpty) {
      _showMessage(t.noClinicHoursForDay);
      return;
    }

    if (state.services.isEmpty) {
      _showMessage(t.noActiveServicesAssigned);
      return;
    }

    final firstServiceId = state.services.first.medicalServiceId;

    if (firstServiceId.isEmpty) {
      _showMessage(t.noValidMedicalService);
      return;
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AddWorkingDayDialog(
          date: date,
          services: _serviceRows(state.services),
          availableShifts: availableShifts,
          weekdayName: _weekdayName,
          shiftLabel: _shiftLabel,
          formatTime: _formatTime,
        );
      },
    );

    if (!mounted || result == null) return;

    final currentState = context.read<ScheduleCubit>().state;

    final currentRows = currentState.isPublished
        ? _availabilityRows(currentState.availability)
        : _draftRows;

    if (currentRows.any(
      (row) => row['work_date']?.toString().startsWith(dateKey) ?? false,
    )) {
      _showMessage(t.aShiftAlreadyExistsForDate);
      return;
    }

    if (currentState.isPublished) {
      await context.read<ScheduleCubit>().addPublishedAvailability(
            doctorId: widget.doctorId,
            medicalServiceId: result['medical_service_id'] as String,
            workDate: DateTime(date.year, date.month, date.day),
            shift: result['shift'] as String,
            startTime: result['start_time'] as String,
            endTime: result['end_time'] as String,
            slotDurationMinutes:
                (result['slot_duration_minutes'] as num?)?.toInt() ?? 30,
          );

      return;
    }

    setState(() {
      _draftRows.add({...result, 'work_date': dateKey});

      _draftRows.sort(
        (a, b) =>
            a['work_date'].toString().compareTo(b['work_date'].toString()),
      );

      _hasUnsavedChanges = true;
    });

    _showMessage(t.workingDayAddedSaveDraft);
  }

  void _removeDraftDay(Map<String, dynamic> row) {
    if (_isBusy) return;

    if (_draftRows.length <= 1) {
      _showMessage(
        'At least one working day is required. '
        'You cannot remove the last day.',
      );
      return;
    }

    setState(() {
      _draftRows.remove(row);
      _hasUnsavedChanges = true;
    });
  }

  Future<void> _saveDraft(ScheduleState state) async {
    if (state.isPublished) {
      _showMessage(t.cannotSavePublishedScheduleAsDraft);
      return;
    }

    if (_draftRows.isEmpty) {
      _showMessage(t.addWorkingDayBeforeSaving);
      return;
    }

    await context.read<ScheduleCubit>().saveDraft(
          doctorId: widget.doctorId,
          month: _selectedMonth,
          availabilityRows: _draftRows
              .map((row) => Map<String, dynamic>.from(row))
              .toList(),
        );
  }

  Future<void> _editPublishedAvailability({
    required DateTime date,
    required Map<String, dynamic> row,
    required ScheduleState state,
  }) async {
    if (!state.isPublished || _isBusy) return;

    final availabilityId = row['id']?.toString();

    if (availabilityId == null || availabilityId.isEmpty) {
      _showMessage(t.availabilityIdMissing);
      return;
    }

    if (state.services.isEmpty) {
      _showMessage(t.noActiveMedicalServicesAvailable);
      return;
    }

    final dayOfWeek = date.weekday % 7;

    final availableShifts = state.operatingHours
        .where((item) => item.dayOfWeek == dayOfWeek && item.isOpen)
        .map(_operatingHourToMap)
        .toList();

    if (availableShifts.isEmpty) {
      _showMessage(t.noClinicHoursForDay);
      return;
    }

    final serviceIds = state.services
        .map((item) => item.medicalServiceId)
        .toSet();

    var selectedServiceId =
        row['medical_service_id']?.toString() ?? '';

    if (!serviceIds.contains(selectedServiceId)) {
      selectedServiceId = state.services.first.medicalServiceId;
    }

    var selectedShift = row['shift']?.toString() ?? '';

    if (!availableShifts.any(
      (item) => item['shift'].toString() == selectedShift,
    )) {
      selectedShift = availableShifts.first['shift'].toString();
    }

    try {
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) {
          return EditPublishedAvailabilityDialog(
            date: date,
            services: _serviceRows(state.services),
            availableShifts: availableShifts,
            initialServiceId: selectedServiceId,
            initialShift: selectedShift,
            initialStartTime: _formatTime(row['start_time']),
            initialEndTime: _formatTime(row['end_time']),
            weekdayName: _weekdayName,
            shiftLabel: _shiftLabel,
            formatTime: _formatTime,
            onValidationError: _showMessage,
          );
        },
      );

      if (!mounted || result == null) return;

      await context.read<ScheduleCubit>().updatePublishedAvailability(
            doctorId: widget.doctorId,
            availabilityId: availabilityId,
            medicalServiceId: result['medical_service_id'] as String,
            workDate: DateTime(date.year, date.month, date.day),
            shift: result['shift'] as String,
            startTime: result['start_time'] as String,
            endTime: result['end_time'] as String,
            slotDurationMinutes:
                (row['slot_duration_minutes'] as num?)?.toInt() ?? 30,
          );
    } catch (error) {
      if (mounted) {
        _showMessage(t.unableToEditAvailability);
      }
    }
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}