import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_schedule_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/repository/schedule_repository.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'schedule_state.dart';

class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const ScheduleState());

  final ScheduleRepository _repository;
  final DateTime Function() _now;

  int _loadRequestId = 0;

  bool get _isBusy =>
      state.status == ScheduleStatus.loading ||
      state.status == ScheduleStatus.saving ||
      state.status == ScheduleStatus.publishing ||
      state.status == ScheduleStatus.deleting;

  /// Returns only active doctor services.
  List<DoctorServiceModel> get activeServices {
    return List.unmodifiable(
      state.services.where((service) => service.isActive),
    );
  }

  /// Returns available clinic shifts for the selected date.
  List<ClinicOperatingHoursModel> getAvailableShifts(DateTime date) {
    final dayOfWeek = date.weekday % 7;

    return List.unmodifiable(
      state.operatingHours.where(
        (hours) => hours.dayOfWeek == dayOfWeek && hours.isOpen,
      ),
    );
  }

  bool _belongsToSelectedMonth(DateTime date) {
    final month = state.selectedMonth;

    if (month == null) return false;

    return date.year == month.year && date.month == month.month;
  }

  bool _hasActiveService(String medicalServiceId) {
    return state.services.any(
      (service) =>
          service.medicalServiceId == medicalServiceId && service.isActive,
    );
  }

  bool _isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  /// Returns true when [date] is earlier than today's date.
  ///
  /// Time components are ignored.
  bool _isPastDate(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);

    return dateOnly.isBefore(today);
  }

  void _emitFailure(String message) {
    if (isClosed) return;

    emit(state.copyWith(status: ScheduleStatus.failure, errorMessage: message));
  }

  /// Prepares the data required by the add availability dialog.
  ///
  /// Past dates cannot be used to create new availability.
  ({List<DoctorServiceModel> services, List<ClinicOperatingHoursModel> shifts})?
  prepareAddAvailability(DateTime date) {
    if (isClosed || _isBusy) return null;

    if (_isPastDate(date)) {
      _emitFailure(t.unableToAddAvailability);
      return null;
    }

    if (state.selectedMonth == null || !_belongsToSelectedMonth(date)) {
      _emitFailure(t.noSelectedMonthAvailable);
      return null;
    }

    if (state.isPublished && state.schedule == null) {
      _emitFailure(t.onlyPublishedScheduleCanBeUpdated);
      return null;
    }

    if (activeServices.isEmpty) {
      _emitFailure(t.noActiveServicesAssigned);
      return null;
    }

    final shifts = getAvailableShifts(date);

    if (shifts.isEmpty) {
      _emitFailure(t.noClinicHoursForDay);
      return null;
    }

    if (hasAvailabilityForDate(date)) {
      _emitFailure(t.onlyOneAvailabilityPerDate);
      return null;
    }

    return (services: activeServices, shifts: shifts);
  }

  /// Prepares and validates the data required by the edit dialog.
  ///
  /// Returns null when the selected availability cannot be edited.
  ({
    String availabilityId,
    List<DoctorServiceModel> services,
    List<ClinicOperatingHoursModel> shifts,
    String selectedServiceId,
    String selectedShift,
  })?
  prepareEditAvailability(ScheduleAvailabilityModel row) {
    if (isClosed || _isBusy) return null;

    if (!state.isPublished) {
      _emitFailure(t.onlyPublishedScheduleCanBeEdited);
      return null;
    }

    final availabilityId = row.id;

    if (availabilityId == null || availabilityId.isEmpty) {
      _emitFailure(t.availabilityIdMissing);
      return null;
    }

    final availabilityExists = state.availability.any(
      (item) => item.id == availabilityId,
    );

    if (!availabilityExists || !_belongsToSelectedMonth(row.workDate)) {
      _emitFailure(t.unableToUpdateAvailability);
      return null;
    }

    final services = activeServices;

    if (services.isEmpty) {
      _emitFailure(t.noActiveMedicalServicesAvailable);
      return null;
    }

    final shifts = getAvailableShifts(row.workDate);

    if (shifts.isEmpty) {
      _emitFailure(t.noClinicHoursForDay);
      return null;
    }

    final serviceIds = services
        .map((service) => service.medicalServiceId)
        .toSet();

    final selectedServiceId = serviceIds.contains(row.medicalServiceId)
        ? row.medicalServiceId
        : services.first.medicalServiceId;

    final selectedShift = shifts.any((item) => item.shift == row.shift)
        ? row.shift
        : shifts.first.shift;

    return (
      availabilityId: availabilityId,
      services: services,
      shifts: shifts,
      selectedServiceId: selectedServiceId,
      selectedShift: selectedShift,
    );
  }

  /// Creates and adds an availability using the current schedule type.
  ///
  /// The Cubit decides whether the row should be added to a draft
  /// or directly to a published schedule.
  Future<bool> addAvailability({
    required String doctorId,
    required DateTime date,
    required Map<String, dynamic> result,
  }) async {
    if (isClosed || _isBusy) return false;

    if (_isPastDate(date)) {
      _emitFailure(t.unableToAddAvailability);
      return false;
    }

    final availability = ScheduleAvailabilityModel(
      medicalServiceId: result['medical_service_id'] as String,
      workDate: DateTime(date.year, date.month, date.day),
      shift: result['shift'] as String,
      startTime: result['start_time'] as String,
      endTime: result['end_time'] as String,
      slotDurationMinutes:
          (result['slot_duration_minutes'] as num?)?.toInt() ?? 30,
    );

    if (state.isPublished) {
      await addPublishedAvailability(
        doctorId: doctorId,
        medicalServiceId: availability.medicalServiceId,
        workDate: availability.workDate,
        shift: availability.shift,
        startTime: availability.startTime,
        endTime: availability.endTime,
        slotDurationMinutes: availability.slotDurationMinutes,
      );

      return !isClosed && state.status == ScheduleStatus.success;
    }

    final added = addDraftRow(availability);

    if (!added) {
      _emitFailure(t.unableToAddAvailability);
    }

    return added;
  }

  /// Parses the edit dialog result and updates the selected availability.
  Future<void> updateAvailability({
    required String doctorId,
    required ScheduleAvailabilityModel row,
    required Map<String, dynamic> result,
  }) async {
    if (isClosed || _isBusy) return;
    final availabilityId = row.id;

    if (availabilityId == null || availabilityId.isEmpty) {
      _emitFailure(t.availabilityIdMissing);
      return;
    }

    await updatePublishedAvailability(
      doctorId: doctorId,
      availabilityId: availabilityId,
      medicalServiceId: result['medical_service_id'] as String,
      workDate: DateTime(
        row.workDate.year,
        row.workDate.month,
        row.workDate.day,
      ),
      shift: result['shift'] as String,
      startTime: result['start_time'] as String,
      endTime: result['end_time'] as String,
      slotDurationMinutes: row.slotDurationMinutes,
    );
  }

  Future<bool> loadMonth({
    required String doctorId,
    required DateTime month,
    bool resetDraft = false,
  }) async {
    if (isClosed) return false;

    final requestId = ++_loadRequestId;
    final selectedMonth = DateTime(month.year, month.month, 1);

    final isSameMonth =
        state.selectedMonth?.year == selectedMonth.year &&
        state.selectedMonth?.month == selectedMonth.month;

    final shouldPreserveDraft =
        isSameMonth && state.hasUnsavedChanges && !resetDraft;

    final preservedRows = shouldPreserveDraft
        ? state.draftRows
        : <ScheduleAvailabilityModel>[];

    emit(
      state.copyWith(
        status: ScheduleStatus.loading,
        selectedMonth: selectedMonth,
        clearError: true,
        clearSchedule: true,
        availability: [],
        draftRows: preservedRows,
        hasUnsavedChanges: shouldPreserveDraft,
      ),
    );

    try {
      final results = await Future.wait<Object?>([
        _repository.getDoctorServices(doctorId),
        _repository.getScheduleForMonth(
          doctorId: doctorId,
          month: selectedMonth,
        ),
        _repository.getClinicOperatingHours(),
      ]);

      if (isClosed || requestId != _loadRequestId) return false;

      final services = results[0] as List<DoctorServiceModel>;
      final schedule = results[1] as DoctorScheduleModel?;
      final operatingHours = results[2] as List<ClinicOperatingHoursModel>;

      final availability = schedule == null
          ? <ScheduleAvailabilityModel>[]
          : await _repository.getAvailabilityForSchedule(schedule.id);

      if (isClosed || requestId != _loadRequestId) return false;

      emit(
        state.copyWith(
          status: ScheduleStatus.loaded,
          selectedMonth: selectedMonth,
          services: services,
          schedule: schedule,
          availability: availability,
          draftRows: shouldPreserveDraft ? preservedRows : availability,
          hasUnsavedChanges: shouldPreserveDraft,
          operatingHours: operatingHours,
          clearSchedule: schedule == null,
          clearError: true,
        ),
      );

      return true;
    } catch (error, stackTrace) {
      if (isClosed || requestId != _loadRequestId) return false;

      mapAppFailure(error, stackTrace).logDiagnostic('Load schedule');

      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.unableToLoadSchedule,
        ),
      );

      return false;
    }
  }

  bool hasAvailabilityForDate(DateTime date) {
    final rows = state.isPublished ? state.availability : state.draftRows;

    return rows.any((row) => _isSameDate(row.workDate, date));
  }

  bool addDraftRow(ScheduleAvailabilityModel row) {
    if (isClosed ||
        _isBusy ||
        state.isPublished ||
        state.selectedMonth == null ||
        _isPastDate(row.workDate)) {
      return false;
    }

    if (!_belongsToSelectedMonth(row.workDate) ||
        hasAvailabilityForDate(row.workDate) ||
        !_hasActiveService(row.medicalServiceId) ||
        row.slotDurationMinutes <= 0) {
      return false;
    }

    emit(
      state.copyWith(
        draftRows: [...state.draftRows, row],
        hasUnsavedChanges: true,
        status: ScheduleStatus.loaded,
        clearError: true,
      ),
    );

    return true;
  }

  bool removeDraftRow(ScheduleAvailabilityModel row) {
    if (isClosed || _isBusy || state.isPublished) return false;

    if (state.draftRows.length <= 1 || !state.draftRows.contains(row)) {
      return false;
    }

    final updatedRows = List<ScheduleAvailabilityModel>.from(state.draftRows)
      ..remove(row);

    emit(
      state.copyWith(
        draftRows: updatedRows,
        hasUnsavedChanges: true,
        status: ScheduleStatus.loaded,
        clearError: true,
      ),
    );

    return true;
  }

  Future<void> saveDraft({required String doctorId}) async {
    if (isClosed || _isBusy) return;

    if (state.isPublished) {
      _emitFailure(t.publishedScheduleRevisionRequired);
      return;
    }

    final month = state.selectedMonth;

    if (month == null) {
      _emitFailure(t.noSelectedMonthAvailable);
      return;
    }

    final availabilityRows = state.draftRows;

    if (availabilityRows.isEmpty) {
      _emitFailure(t.addWorkingDayBeforeSaving);
      return;
    }

    final hasDateOutsideMonth = availabilityRows.any(
      (row) => !_belongsToSelectedMonth(row.workDate),
    );

    if (hasDateOutsideMonth) {
      _emitFailure(t.unableToSaveScheduleDraft);
      return;
    }

    final dates = availabilityRows
        .map(
          (row) =>
              DateTime(row.workDate.year, row.workDate.month, row.workDate.day),
        )
        .toSet();

    if (dates.length != availabilityRows.length) {
      _emitFailure(t.onlyOneAvailabilityPerDate);
      return;
    }

    emit(state.copyWith(status: ScheduleStatus.saving, clearError: true));

    try {
      await _repository.saveDraft(
        doctorId: doctorId,
        month: month,
        availabilityRows: availabilityRows,
      );

      if (isClosed) return;

      final loaded = await loadMonth(
        doctorId: doctorId,
        month: month,
        resetDraft: true,
      );

      if (!loaded || isClosed) return;

      emit(
        state.copyWith(
          status: ScheduleStatus.success,
          hasUnsavedChanges: false,
          clearError: true,
        ),
      );
    } catch (error, stackTrace) {
      if (isClosed) return;

      mapAppFailure(error, stackTrace).logDiagnostic('Save draft');

      _emitFailure(t.unableToSaveScheduleDraft);
    }
  }

  Future<void> publishSchedule({
    required String doctorId,
    required DateTime month,
  }) async {
    if (isClosed || _isBusy) return;

    final schedule = state.schedule;
    final selectedMonth = state.selectedMonth;

    if (selectedMonth == null ||
        selectedMonth.year != month.year ||
        selectedMonth.month != month.month) {
      _emitFailure(t.noSelectedMonthAvailable);
      return;
    }

    if (schedule == null || !schedule.isDraft) {
      _emitFailure(t.loadSavedDraftBeforePublishing);
      return;
    }

    if (state.hasUnsavedChanges) {
      _emitFailure(t.unableToPublishSchedule);
      return;
    }

    if (state.availability.isEmpty) {
      _emitFailure(t.addWorkingDayBeforePublishing);
      return;
    }

    emit(state.copyWith(status: ScheduleStatus.publishing, clearError: true));

    try {
      await _repository.publishSchedule(schedule.id);

      if (isClosed) return;

      final loaded = await loadMonth(
        doctorId: doctorId,
        month: selectedMonth,
        resetDraft: true,
      );

      if (!loaded || isClosed) return;

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      mapAppFailure(error, stackTrace).logDiagnostic('Publish schedule');

      _emitFailure(t.unableToPublishSchedule);
    }
  }

  Future<void> updatePublishedAvailability({
    required String doctorId,
    required String availabilityId,
    required String medicalServiceId,
    required DateTime workDate,
    required String shift,
    required String startTime,
    required String endTime,
    int slotDurationMinutes = 30,
  }) async {
    if (isClosed || _isBusy) return;

    if (!state.isPublished) {
      _emitFailure(t.onlyPublishedScheduleCanBeEdited);
      return;
    }

    final month = state.selectedMonth;

    if (month == null) {
      _emitFailure(t.noSelectedMonthAvailable);
      return;
    }

    final availabilityExists = state.availability.any(
      (row) => row.id == availabilityId,
    );

    if (!availabilityExists ||
        !_belongsToSelectedMonth(workDate) ||
        slotDurationMinutes <= 0 ||
        !_hasActiveService(medicalServiceId)) {
      _emitFailure(t.unableToUpdateAvailability);
      return;
    }

    final hasDateConflict = state.availability.any(
      (row) => row.id != availabilityId && _isSameDate(row.workDate, workDate),
    );

    if (hasDateConflict) {
      _emitFailure(t.onlyOneAvailabilityPerDate);
      return;
    }

    emit(state.copyWith(status: ScheduleStatus.saving, clearError: true));

    try {
      await _repository.updatePublishedAvailability(
        availabilityId: availabilityId,
        medicalServiceId: medicalServiceId,
        workDate: workDate,
        shift: shift,
        startTime: startTime,
        endTime: endTime,
        slotDurationMinutes: slotDurationMinutes,
      );

      if (isClosed) return;

      final loaded = await loadMonth(
        doctorId: doctorId,
        month: month,
        resetDraft: true,
      );

      if (!loaded || isClosed) return;

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      mapAppFailure(error, stackTrace).logDiagnostic('Update availability');

      _emitFailure(t.unableToUpdateAvailability);
    }
  }

  /// Deletes an availability from a published schedule.
  ///
  /// An availability linked to an appointment cannot be deleted
  /// because the database enforces the foreign key constraint.
  Future<void> deletePublishedAvailability({
    required String doctorId,
    required String availabilityId,
  }) async {
    if (isClosed || _isBusy) return;

    if (!state.isPublished) {
      _emitFailure(t.onlyPublishedScheduleCanBeEdited);
      return;
    }

    if (availabilityId.isEmpty) {
      _emitFailure(t.availabilityIdMissing);
      return;
    }

    final month = state.selectedMonth;

    if (month == null) {
      _emitFailure(t.noSelectedMonthAvailable);
      return;
    }

    final matchingRows = state.availability
        .where((row) => row.id == availabilityId)
        .toList(growable: false);

    if (matchingRows.isEmpty ||
        !_belongsToSelectedMonth(matchingRows.first.workDate)) {
      _emitFailure(t.unableToDeleteAvailability);
      return;
    }

    emit(state.copyWith(status: ScheduleStatus.deleting, clearError: true));

    try {
      await _repository.deletePublishedAvailability(availabilityId);

      if (isClosed) return;

      final loaded = await loadMonth(
        doctorId: doctorId,
        month: month,
        resetDraft: true,
      );

      if (!loaded || isClosed) return;

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      mapAppFailure(
        error,
        stackTrace,
      ).logDiagnostic('Delete published availability');

      _emitFailure(t.unableToDeleteAvailability);
    }
  }

  Future<void> addPublishedAvailability({
    required String doctorId,
    required String medicalServiceId,
    required DateTime workDate,
    required String shift,
    required String startTime,
    required String endTime,
    int slotDurationMinutes = 30,
  }) async {
    if (isClosed || _isBusy) return;

    if (_isPastDate(workDate)) {
      _emitFailure(t.unableToAddAvailability);
      return;
    }

    final schedule = state.schedule;
    final month = state.selectedMonth;

    if (!state.isPublished || schedule == null) {
      _emitFailure(t.onlyPublishedScheduleCanBeUpdated);
      return;
    }

    if (month == null) {
      _emitFailure(t.noSelectedMonthAvailable);
      return;
    }

    if (!_belongsToSelectedMonth(workDate)) {
      _emitFailure(t.noSelectedMonthAvailable);
      return;
    }

    if (hasAvailabilityForDate(workDate)) {
      _emitFailure(t.onlyOneAvailabilityPerDate);
      return;
    }

    if (slotDurationMinutes <= 0 || !_hasActiveService(medicalServiceId)) {
      _emitFailure(t.unableToAddAvailability);
      return;
    }

    emit(state.copyWith(status: ScheduleStatus.saving, clearError: true));

    try {
      await _repository.addPublishedAvailability(
        scheduleId: schedule.id,
        doctorId: doctorId,
        medicalServiceId: medicalServiceId,
        workDate: workDate,
        shift: shift,
        startTime: startTime,
        endTime: endTime,
        slotDurationMinutes: slotDurationMinutes,
      );

      if (isClosed) return;

      final loaded = await loadMonth(
        doctorId: doctorId,
        month: month,
        resetDraft: true,
      );

      if (!loaded || isClosed) return;

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      mapAppFailure(
        error,
        stackTrace,
      ).logDiagnostic('Add published availability');

      _emitFailure(t.unableToAddAvailability);
    }
  }
}
