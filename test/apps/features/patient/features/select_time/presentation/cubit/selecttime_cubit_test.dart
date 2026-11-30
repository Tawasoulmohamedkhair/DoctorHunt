import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/repository/appointment_repository.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_schedule_repository.dart';
import 'package:doctor_hunt/apps/features/patient/features/select_time/presentation/cubit/selecttime_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/select_time/presentation/cubit/selecttime_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDoctorScheduleRepository extends Mock
    implements DoctorScheduleRepository {}

class MockAppointmentRepository extends Mock implements AppointmentRepository {}

void main() {
  late MockDoctorScheduleRepository scheduleRepository;
  late MockAppointmentRepository appointmentRepository;
  late SelectTimeCubit cubit;

  final now = DateTime.now();

  final tomorrow = DateTime(now.year, now.month, now.day + 1);

  final month = DateTime(tomorrow.year, tomorrow.month);

  final tomorrowKey = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);

  const doctorId = 'doctor-1';
  const availabilityId = 'availability-1';

  Map<String, dynamic> availability({
    String id = availabilityId,
    String? workDate,
    String start = '09:00:00',
    String end = '12:00:00',
    int duration = 60,
  }) {
    final date =
        workDate ??
        '${tomorrow.year.toString().padLeft(4, '0')}-'
            '${tomorrow.month.toString().padLeft(2, '0')}-'
            '${tomorrow.day.toString().padLeft(2, '0')}';

    return {
      'id': id,
      'doctor_id': doctorId,
      'work_date': date,
      'shift': 'morning',
      'start_time': start,
      'end_time': end,
      'slot_duration_minutes': duration,
    };
  }

  const firstSlot = BookingTimeSlot(
    availabilityId: availabilityId,
    time: '09:00',
    label: '9:00 AM',
  );

  const secondSlot = BookingTimeSlot(
    availabilityId: availabilityId,
    time: '10:00',
    label: '10:00 AM',
  );

  const thirdSlot = BookingTimeSlot(
    availabilityId: availabilityId,
    time: '11:00',
    label: '11:00 AM',
  );

  void stubAvailability({
    List<Map<String, dynamic>>? rows,
    List<Map<String, dynamic>> booked = const [],
  }) {
    final data = rows ?? [availability()];

    when(
      () => scheduleRepository.getDoctorAvailabilityForMonth(
        doctorId: doctorId,
        month: month,
      ),
    ).thenAnswer((_) async => data);

    if (data.isNotEmpty) {
      final ids = data.map((row) => row['id'] as String).toList();

      when(
        () => scheduleRepository.getBookedSlots(ids),
      ).thenAnswer((_) async => booked);
    }
  }

  setUp(() {
    scheduleRepository = MockDoctorScheduleRepository();
    appointmentRepository = MockAppointmentRepository();

    cubit = SelectTimeCubit(scheduleRepository, appointmentRepository);
  });

  tearDown(() async {
    await cubit.close();
  });

  group('Initial State', () {
    test('has the current month and default values', () {
      expect(cubit.state.displayedMonth, DateTime(now.year, now.month));

      expect(cubit.state.selectedDate, isNull);
      expect(cubit.state.selectedSlot, isNull);
      expect(cubit.state.slotsByDate, isEmpty);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.isBooking, isFalse);
      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.bookingError, isNull);
      expect(cubit.state.bookingId, isNull);
    });
  });

  group('loadMonth', () {
    blocTest<SelectTimeCubit, SelectTimeState>(
      'emits loading and then all future available slots',
      build: () {
        stubAvailability();
        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      expect: () => [
        SelectTimeState(displayedMonth: month, isLoading: true),
        SelectTimeState(
          displayedMonth: month,
          slotsByDate: {
            tomorrowKey: [firstSlot, secondSlot, thirdSlot],
          },
        ),
      ],
      verify: (_) {
        verify(
          () => scheduleRepository.getDoctorAvailabilityForMonth(
            doctorId: doctorId,
            month: month,
          ),
        ).called(1);

        verify(
          () => scheduleRepository.getBookedSlots([availabilityId]),
        ).called(1);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'normalizes the requested month to its first day',
      build: () {
        stubAvailability();
        return cubit;
      },
      act: (cubit) =>
          cubit.loadMonth(doctorId, DateTime(month.year, month.month, 20)),
      verify: (cubit) {
        expect(cubit.state.displayedMonth, month);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'excludes booked slots',
      build: () {
        stubAvailability(
          booked: [
            {'availability_id': availabilityId, 'appointment_time': '10:00:00'},
          ],
        );
        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        final slots = cubit.state.slotsByDate[tomorrowKey]!;

        expect(slots.map((slot) => slot.time).toList(), ['09:00', '11:00']);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'normalizes booked time before comparing it',
      build: () {
        stubAvailability(
          booked: [
            {'availability_id': availabilityId, 'appointment_time': '9:00:00'},
          ],
        );
        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        final slots = cubit.state.slotsByDate[tomorrowKey]!;

        expect(slots.map((slot) => slot.time).toList(), ['10:00', '11:00']);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not request booked slots when availability is empty',
      build: () {
        stubAvailability(rows: []);
        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      expect: () => [
        SelectTimeState(displayedMonth: month, isLoading: true),
        SelectTimeState(displayedMonth: month),
      ],
      verify: (_) {
        verifyNever(() => scheduleRepository.getBookedSlots(any()));
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'excludes slots from past dates',
      build: () {
        final yesterday = now.subtract(const Duration(days: 1));

        final pastDate =
            '${yesterday.year.toString().padLeft(4, '0')}-'
            '${yesterday.month.toString().padLeft(2, '0')}-'
            '${yesterday.day.toString().padLeft(2, '0')}';

        stubAvailability(rows: [availability(workDate: pastDate)]);

        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        expect(cubit.state.slotsByDate, isEmpty);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'ignores availability with zero or negative duration',
      build: () {
        stubAvailability(
          rows: [
            availability(duration: 0),
            availability(id: 'availability-2', duration: -30),
          ],
        );

        when(
          () => scheduleRepository.getBookedSlots([
            availabilityId,
            'availability-2',
          ]),
        ).thenAnswer((_) async => []);

        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        expect(cubit.state.slotsByDate, isEmpty);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not generate incomplete slots beyond the end time',
      build: () {
        stubAvailability(
          rows: [
            availability(start: '09:00:00', end: '10:30:00', duration: 60),
          ],
        );
        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        final slots = cubit.state.slotsByDate[tomorrowKey]!;

        expect(slots.map((slot) => slot.time).toList(), ['09:00']);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'sorts slots by time',
      build: () {
        final rows = [
          availability(
            id: 'availability-2',
            start: '13:00:00',
            end: '15:00:00',
          ),
          availability(
            id: 'availability-1',
            start: '09:00:00',
            end: '11:00:00',
          ),
        ];

        stubAvailability(rows: rows);

        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        final slots = cubit.state.slotsByDate[tomorrowKey]!;

        expect(slots.map((slot) => slot.time).toList(), [
          '09:00',
          '10:00',
          '13:00',
          '14:00',
        ]);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'supports afternoon labels',
      build: () {
        stubAvailability(
          rows: [availability(start: '13:00:00', end: '15:00:00')],
        );
        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        final slots = cubit.state.slotsByDate[tomorrowKey]!;

        expect(slots.first.label, '1:00 PM');
        expect(slots.last.label, '2:00 PM');
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'supports midnight and noon labels',
      build: () {
        stubAvailability(
          rows: [
            availability(start: '00:00:00', end: '13:00:00', duration: 60),
          ],
        );
        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        final slots = cubit.state.slotsByDate[tomorrowKey]!;

        expect(slots.first.label, '12:00 AM');
        expect(slots[12].label, '12:00 PM');
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'emits error when loading availability fails',
      build: () {
        when(
          () => scheduleRepository.getDoctorAvailabilityForMonth(
            doctorId: doctorId,
            month: month,
          ),
        ).thenThrow(Exception('Network error'));

        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        expect(cubit.state.isLoading, isFalse);
        expect(cubit.state.errorMessage, isNotNull);
        expect(cubit.state.slotsByDate, isEmpty);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'emits error when loading booked slots fails',
      build: () {
        stubAvailability();

        when(
          () => scheduleRepository.getBookedSlots([availabilityId]),
        ).thenThrow(Exception('Failed to load booked slots'));

        return cubit;
      },
      act: (cubit) => cubit.loadMonth(doctorId, month),
      verify: (cubit) {
        expect(cubit.state.errorMessage, isNotNull);
        expect(cubit.state.slotsByDate, isEmpty);
      },
    );

    test(
      'ignores an older month response when a newer request completes first',
      () async {
        final nextMonth = DateTime(month.year, month.month + 1);

        final firstRequest = Completer<List<Map<String, dynamic>>>();
        final secondRequest = Completer<List<Map<String, dynamic>>>();

        when(
          () => scheduleRepository.getDoctorAvailabilityForMonth(
            doctorId: doctorId,
            month: month,
          ),
        ).thenAnswer((_) => firstRequest.future);

        when(
          () => scheduleRepository.getDoctorAvailabilityForMonth(
            doctorId: doctorId,
            month: nextMonth,
          ),
        ).thenAnswer((_) => secondRequest.future);

        final firstLoad = cubit.loadMonth(doctorId, month);
        final secondLoad = cubit.loadMonth(doctorId, nextMonth);

        secondRequest.complete([]);

        await secondLoad;

        expect(cubit.state.displayedMonth, nextMonth);

        firstRequest.complete([]);

        await firstLoad;

        expect(cubit.state.displayedMonth, nextMonth);
        expect(cubit.state.slotsByDate, isEmpty);
      },
    );
  });

  group('selectDate', () {
    blocTest<SelectTimeCubit, SelectTimeState>(
      'selects an available date',
      build: () {
        stubAvailability();
        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);

        cubit.selectDate(
          DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 15),
        );
      },
      verify: (cubit) {
        expect(cubit.state.selectedDate, tomorrowKey);
        expect(cubit.state.selectedDateSlots, hasLength(3));
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not select an unavailable date',
      build: () {
        stubAvailability();
        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow.add(const Duration(days: 1)));
      },
      verify: (cubit) {
        expect(cubit.state.selectedDate, isNull);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'clears previously selected slot when selecting another date',
      build: () {
        stubAvailability(
          rows: [
            availability(),
            availability(
              id: 'availability-2',
              workDate:
                  '${DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 1).year}-'
                  '${DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 1).month.toString().padLeft(2, '0')}-'
                  '${DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 1).day.toString().padLeft(2, '0')}',
            ),
          ],
        );

        when(
          () => scheduleRepository.getBookedSlots([
            availabilityId,
            'availability-2',
          ]),
        ).thenAnswer((_) async => []);

        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);

        cubit.selectDate(tomorrow);
        cubit.selectTime(firstSlot);

        cubit.selectDate(tomorrow.add(const Duration(days: 1)));
      },
      verify: (cubit) {
        expect(cubit.state.selectedSlot, isNull);
        expect(
          cubit.state.selectedDate,
          DateUtils.dateOnly(tomorrow.add(const Duration(days: 1))),
        );
      },
    );
  });

  group('selectTime', () {
    blocTest<SelectTimeCubit, SelectTimeState>(
      'selects a valid slot for the selected date',
      build: () {
        stubAvailability();
        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow);
        cubit.selectTime(firstSlot);
      },
      verify: (cubit) {
        expect(cubit.state.selectedSlot, firstSlot);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not select a slot when no date is selected',
      build: () => cubit,
      act: (cubit) => cubit.selectTime(firstSlot),
      verify: (cubit) {
        expect(cubit.state.selectedSlot, isNull);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not select a slot that is not available',
      build: () {
        stubAvailability();
        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow);

        cubit.selectTime(
          const BookingTimeSlot(
            availabilityId: 'invalid-id',
            time: '15:00',
            label: '3:00 PM',
          ),
        );
      },
      verify: (cubit) {
        expect(cubit.state.selectedSlot, isNull);
      },
    );
  });

  group('confirmBooking', () {
    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not book when no date is selected',
      build: () => cubit,
      act: (cubit) => cubit.confirmBooking(doctorId: doctorId),
      verify: (_) {
        verifyNever(
          () => appointmentRepository.bookAppointment(
            availabilityId: any(named: 'availabilityId'),
            appointmentTime: any(named: 'appointmentTime'),
          ),
        );
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not book when no slot is selected',
      build: () {
        stubAvailability();
        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow);

        await cubit.confirmBooking(doctorId: doctorId);
      },
      verify: (_) {
        verifyNever(
          () => appointmentRepository.bookAppointment(
            availabilityId: any(named: 'availabilityId'),
            appointmentTime: any(named: 'appointmentTime'),
          ),
        );
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'books appointment successfully',
      build: () {
        stubAvailability();

        when(
          () => appointmentRepository.bookAppointment(
            availabilityId: availabilityId,
            appointmentTime: '09:00:00',
          ),
        ).thenAnswer((_) async => 'booking-1');

        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow);
        cubit.selectTime(firstSlot);

        await cubit.confirmBooking(doctorId: doctorId);
      },
      verify: (cubit) {
        expect(cubit.state.isBooking, isFalse);
        expect(cubit.state.bookingId, 'booking-1');
        expect(cubit.state.bookingError, isNull);

        verify(
          () => appointmentRepository.bookAppointment(
            availabilityId: availabilityId,
            appointmentTime: '09:00:00',
          ),
        ).called(1);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'does not submit duplicate booking requests',
      build: () {
        stubAvailability();

        when(
          () => appointmentRepository.bookAppointment(
            availabilityId: availabilityId,
            appointmentTime: '09:00:00',
          ),
        ).thenAnswer(
          (_) => Future.delayed(
            const Duration(milliseconds: 100),
            () => 'booking-1',
          ),
        );

        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow);
        cubit.selectTime(firstSlot);

        final firstRequest = cubit.confirmBooking(doctorId: doctorId);

        await cubit.confirmBooking(doctorId: doctorId);

        await firstRequest;
      },
      verify: (_) {
        verify(
          () => appointmentRepository.bookAppointment(
            availabilityId: availabilityId,
            appointmentTime: '09:00:00',
          ),
        ).called(1);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'clears previous booking error before retrying',
      build: () {
        stubAvailability();

        var attempts = 0;

        when(
          () => appointmentRepository.bookAppointment(
            availabilityId: availabilityId,
            appointmentTime: '09:00:00',
          ),
        ).thenAnswer((_) async {
          attempts++;

          if (attempts == 1) {
            throw Exception('Booking failed');
          }

          return 'booking-2';
        });

        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow);
        cubit.selectTime(firstSlot);

        await cubit.confirmBooking(doctorId: doctorId);

        // loadMonth after the failed booking clears the selection.
        // Select the date and slot again before retrying.
        cubit.selectDate(tomorrow);
        cubit.selectTime(firstSlot);

        await cubit.confirmBooking(doctorId: doctorId);
      },
      verify: (cubit) {
        expect(cubit.state.bookingId, 'booking-2');
        expect(cubit.state.bookingError, isNull);
        expect(cubit.state.isBooking, isFalse);
      },
    );

    blocTest<SelectTimeCubit, SelectTimeState>(
      'refreshes availability and preserves booking error after failure',
      build: () {
        stubAvailability();

        when(
          () => appointmentRepository.bookAppointment(
            availabilityId: availabilityId,
            appointmentTime: '09:00:00',
          ),
        ).thenThrow(Exception('Booking failed'));

        return cubit;
      },
      act: (cubit) async {
        await cubit.loadMonth(doctorId, month);
        cubit.selectDate(tomorrow);
        cubit.selectTime(firstSlot);

        await cubit.confirmBooking(doctorId: doctorId);
      },
      verify: (cubit) {
        expect(cubit.state.isBooking, isFalse);
        expect(cubit.state.bookingError, isNotNull);
        expect(cubit.state.errorMessage, isNull);

        verify(
          () => scheduleRepository.getDoctorAvailabilityForMonth(
            doctorId: doctorId,
            month: month,
          ),
        ).called(2);
      },
    );
  });
}
