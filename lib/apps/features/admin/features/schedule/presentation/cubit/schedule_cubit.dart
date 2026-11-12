import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_schedule_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/repository/schedule_repository.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'schedule_state.dart';

class ScheduleCubit extends Cubit<ScheduleState> {
  ScheduleCubit(this._repository) : super(const ScheduleState());

  final ScheduleRepository _repository;

  Future<void> loadMonth({
    required String doctorId,
    required DateTime month,
  }) async {
    if (isClosed) return;

    final selectedMonth = DateTime(month.year, month.month, 1);

    emit(
      state.copyWith(
        status: ScheduleStatus.loading,
        selectedMonth: selectedMonth,
        clearError: true,
        clearSchedule: true,
        availability: [],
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

      if (isClosed) return;

      final services = results[0] as List<DoctorServiceModel>;
      final schedule = results[1] as DoctorScheduleModel?;
      final operatingHours = results[2] as List<ClinicOperatingHoursModel>;

      final availability = schedule == null
          ? <ScheduleAvailabilityModel>[]
          : await _repository.getAvailabilityForSchedule(schedule.id);

      emit(
        state.copyWith(
          status: ScheduleStatus.loaded,
          selectedMonth: selectedMonth,
          services: services.cast(),
          schedule: schedule,
          availability: availability,
          operatingHours: operatingHours.cast(),
          clearSchedule: schedule == null,
          clearError: true,
        ),
      );
    } catch (error, stackTrace) {
      if (isClosed) return;

      debugPrint('Load schedule error: $error');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.unableToLoadSchedule,
        ),
      );
    }
  }

  Future<void> saveDraft({
    required String doctorId,
    required DateTime month,
    required List<Map<String, dynamic>> availabilityRows,
  }) async {
    if (isClosed) return;

    if (state.isPublished) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.publishedScheduleRevisionRequired,
        ),
      );
      return;
    }

    // Prevent duplicate availability dates.
    final dates = availabilityRows
        .map((row) => row['work_date'].toString().substring(0, 10))
        .toList();

    if (dates.toSet().length != dates.length) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.onlyOneAvailabilityPerDate,
        ),
      );
      return;
    }

    emit(state.copyWith(status: ScheduleStatus.saving, clearError: true));

    try {
      final monthStart = DateTime(month.year, month.month, 1);

      // final models = availabilityRows
      //     .map(ScheduleAvailabilityModel.fromJson)
      //     .toList();
      final models = availabilityRows
          .map(ScheduleAvailabilityModel.fromDraftJson)
          .toList();

      await _repository.saveDraft(
        doctorId: doctorId,
        month: monthStart,
        availabilityRows: models,
      );

      if (isClosed) return;

      await loadMonth(doctorId: doctorId, month: monthStart);

      if (isClosed || state.status == ScheduleStatus.failure) {
        return;
      }

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      debugPrint('Save draft error: $error');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.unableToSaveScheduleDraft,
        ),
      );
    }
  }

  Future<void> publishSchedule({
    required String doctorId,
    required DateTime month,
  }) async {
    if (isClosed) return;

    final schedule = state.schedule;

    if (schedule == null || !schedule.isDraft) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.loadSavedDraftBeforePublishing,
        ),
      );
      return;
    }

    if (state.availability.isEmpty) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.addWorkingDayBeforePublishing,
        ),
      );
      return;
    }

    emit(state.copyWith(status: ScheduleStatus.publishing, clearError: true));

    try {
      await _repository.publishSchedule(schedule.id);

      if (isClosed) return;

      await loadMonth(doctorId: doctorId, month: month);

      if (isClosed || state.status == ScheduleStatus.failure) {
        return;
      }

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      debugPrint('Publish schedule error: $error');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.unableToPublishSchedule,
        ),
      );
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
    if (isClosed) return;

    if (!state.isPublished) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.onlyPublishedScheduleCanBeEdited,
        ),
      );
      return;
    }

    final month = state.selectedMonth;

    if (month == null) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.noSelectedMonthAvailable,
        ),
      );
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

      await loadMonth(doctorId: doctorId, month: month);

      if (isClosed || state.status == ScheduleStatus.failure) {
        return;
      }

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      debugPrint('Update availability error: $error');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.unableToUpdateAvailability,
        ),
      );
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
    if (isClosed) return;

    final schedule = state.schedule;
    final month = state.selectedMonth;

    if (!state.isPublished || schedule == null) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.onlyPublishedScheduleCanBeUpdated,
        ),
      );
      return;
    }

    if (month == null) {
      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.noSelectedMonthAvailable,
        ),
      );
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

      await loadMonth(doctorId: doctorId, month: month);

      if (isClosed || state.status == ScheduleStatus.failure) {
        return;
      }

      emit(state.copyWith(status: ScheduleStatus.success, clearError: true));
    } catch (error, stackTrace) {
      if (isClosed) return;

      debugPrint('Add published availability error: $error');
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: ScheduleStatus.failure,
          errorMessage: t.unableToAddAvailability,
        ),
      );
    }
  }
}
