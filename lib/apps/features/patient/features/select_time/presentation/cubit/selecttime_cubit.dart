import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_schedule_repository.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'selecttime_state.dart';

class SelectTimeCubit extends Cubit<SelectTimeState> {
  final DoctorScheduleRepository _scheduleRepository;
  final AppointmentRepository _appointmentRepository;

  SelectTimeCubit(this._scheduleRepository, this._appointmentRepository)
    : super(
        SelectTimeState(
          displayedMonth: DateTime(DateTime.now().year, DateTime.now().month),
        ),
      );

  int _loadRequestId = 0;

  Future<void> loadMonth(String doctorId, DateTime month) {
    return _loadMonth(doctorId, month);
  }

  Future<void> _loadMonth(
    String doctorId,
    DateTime month, {
    String? bookingError,
  }) async {
    final requestId = ++_loadRequestId;
    final normalizedMonth = DateTime(month.year, month.month);

    emit(
      SelectTimeState(
        displayedMonth: normalizedMonth,
        isLoading: true,
        bookingError: bookingError,
      ),
    );

    try {
      final availability = await _scheduleRepository
          .getDoctorAvailabilityForMonth(
            doctorId: doctorId,
            month: normalizedMonth,
          );

      if (isClosed || requestId != _loadRequestId) return;

      final ids = availability
          .map((row) => row['id'] as String)
          .toSet()
          .toList();

      final bookedRows = ids.isEmpty
          ? <Map<String, dynamic>>[]
          : await _scheduleRepository.getBookedSlots(ids);

      if (isClosed || requestId != _loadRequestId) return;

      final bookedKeys = bookedRows.map((row) {
        final id = row['availability_id'] as String;
        final time = _normalizeTime(row['appointment_time'].toString());

        return '$id|$time';
      }).toSet();

      // DateTime.now() uses the device's local time.
      // The app device is expected to use Oman time (Asia/Muscat).
      final now = DateTime.now();
      final slotsByDate = <DateTime, List<BookingTimeSlot>>{};

      for (final row in availability) {
        final workDate = DateTime.parse(row['work_date'] as String);
        final dateKey = DateTime(workDate.year, workDate.month, workDate.day);

        final start = _parseTime(row['start_time'].toString());
        final end = _parseTime(row['end_time'].toString());
        final duration = row['slot_duration_minutes'] as int;
        final availabilityId = row['id'] as String;

        if (duration <= 0) continue;

        var minutes = start.hour * 60 + start.minute;
        final endMinutes = end.hour * 60 + end.minute;

        while (minutes + duration <= endMinutes) {
          final hour = minutes ~/ 60;
          final minute = minutes % 60;
          final time = _formatTime(hour, minute);

          final slotDateTime = DateTime(
            dateKey.year,
            dateKey.month,
            dateKey.day,
            hour,
            minute,
          );

          final isFuture = slotDateTime.isAfter(now);
          final isBooked = bookedKeys.contains('$availabilityId|$time');

          if (isFuture && !isBooked) {
            slotsByDate.putIfAbsent(dateKey, () => []);

            slotsByDate[dateKey]!.add(
              BookingTimeSlot(
                availabilityId: availabilityId,
                time: time,
                label: _formatLabel(hour, minute),
              ),
            );
          }

          minutes += duration;
        }
      }

      for (final slots in slotsByDate.values) {
        slots.sort((a, b) => a.time.compareTo(b.time));
      }

      if (isClosed || requestId != _loadRequestId) return;

      emit(
        SelectTimeState(
          displayedMonth: normalizedMonth,
          slotsByDate: slotsByDate,
          bookingError: bookingError,
        ),
      );
    } catch (e) {
      if (isClosed || requestId != _loadRequestId) return;

      emit(
        SelectTimeState(
          displayedMonth: normalizedMonth,
          errorMessage: t.unableToLoadAvailableTimes,
          bookingError: bookingError,
        ),
      );
    }
  }

  void selectDate(DateTime date) {
    final normalized = DateUtils.dateOnly(date);

    if (!state.isDateAvailable(normalized)) return;

    emit(
      state.copyWith(
        selectedDate: normalized,
        clearSelectedSlot: true,
        clearError: true,
        clearBookingError: true,
        clearBookingId: true,
      ),
    );
  }

  void selectTime(BookingTimeSlot slot) {
    if (state.selectedDate == null || !state.selectedDateSlots.contains(slot)) {
      return;
    }

    emit(
      state.copyWith(
        selectedSlot: slot,
        clearBookingError: true,
        clearBookingId: true,
      ),
    );
  }

  Future<void> confirmBooking({required String doctorId}) async {
    final slot = state.selectedSlot;

    if (slot == null ||
        state.selectedDate == null ||
        state.isBooking ||
        state.isLoading) {
      return;
    }

    emit(
      state.copyWith(
        isBooking: true,
        clearBookingError: true,
        clearBookingId: true,
      ),
    );

    try {
      final bookingId = await _appointmentRepository.bookAppointment(
        availabilityId: slot.availabilityId,
        appointmentTime: '${slot.time}:00',
      );

      if (isClosed) return;

      emit(
        state.copyWith(
          isBooking: false,
          bookingId: bookingId,
          clearBookingError: true,
        ),
      );
    } catch (e) {
      if (isClosed) return;

      // Refresh availability while preserving the booking failure message.
      await _loadMonth(
        doctorId,
        state.displayedMonth,
        bookingError: t.unableToBookAppointment,
      );
    }
  }

  static TimeOfDay _parseTime(String value) {
    final parts = value.split(':');

    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  static String _formatTime(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  static String _normalizeTime(String value) {
    final parts = value.split(':');

    return '${parts[0].padLeft(2, '0')}:'
        '${parts[1].padLeft(2, '0')}';
  }

  static String _formatLabel(int hour, int minute) {
    final period = hour >= 12 ? t.pm : t.am;
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Future<void> close() {
    _loadRequestId++;

    return super.close();
  }
}
