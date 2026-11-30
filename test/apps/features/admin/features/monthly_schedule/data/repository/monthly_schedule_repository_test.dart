import 'dart:async';

import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/repository/monthly_schedule_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilder extends Mock
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  MockPostgrestFilterBuilder(this.result);

  final List<Map<String, dynamic>> result;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) {
    return Future.value(result).then<R>(onValue, onError: onError);
  }
}

void main() {
  late MockSupabaseClient supabaseClient;
  late MonthlyScheduleRepository repository;

  late MockSupabaseQueryBuilder doctorsQuery;
  late MockSupabaseQueryBuilder schedulesQuery;
  late MockSupabaseQueryBuilder availabilityQuery;

  late MockPostgrestFilterBuilder doctorsBuilder;
  late MockPostgrestFilterBuilder schedulesBuilder;
  late MockPostgrestFilterBuilder availabilityBuilder;

  setUp(() {
    supabaseClient = MockSupabaseClient();
    repository = MonthlyScheduleRepository(supabaseClient);

    doctorsQuery = MockSupabaseQueryBuilder();
    schedulesQuery = MockSupabaseQueryBuilder();
    availabilityQuery = MockSupabaseQueryBuilder();

    doctorsBuilder = MockPostgrestFilterBuilder([]);
    schedulesBuilder = MockPostgrestFilterBuilder([]);
    availabilityBuilder = MockPostgrestFilterBuilder([]);
  });

  group('MonthlyScheduleRepository', () {
    group('getMonthlySchedule', () {
      const doctorColumns = 'id, full_name, is_active';

      const scheduleColumns = 'id, doctor_id, month_start, status, version';

      const availabilityColumns =
          'id, schedule_id, doctor_id, medical_service_id, '
          'work_date, shift, start_time, end_time, '
          'slot_duration_minutes';

      void stubDoctorQuery(List<Map<String, dynamic>> doctors) {
        doctorsBuilder = MockPostgrestFilterBuilder(doctors);

        when(
          () => supabaseClient.from('doctors'),
        ).thenAnswer((_) => doctorsQuery);

        when(
          () => doctorsQuery.select(doctorColumns),
        ).thenAnswer((_) => doctorsBuilder);

        when(
          () => doctorsBuilder.order('full_name'),
        ).thenAnswer((_) => doctorsBuilder);

        when(
          () => doctorsBuilder.order('id'),
        ).thenAnswer((_) => doctorsBuilder);
      }

      void stubScheduleQuery(List<Map<String, dynamic>> schedules) {
        schedulesBuilder = MockPostgrestFilterBuilder(schedules);

        when(
          () => supabaseClient.from('doctor_schedules'),
        ).thenAnswer((_) => schedulesQuery);

        when(
          () => schedulesQuery.select(scheduleColumns),
        ).thenAnswer((_) => schedulesBuilder);

        when(
          () => schedulesBuilder.eq('month_start', '2026-11-01'),
        ).thenAnswer((_) => schedulesBuilder);

        when(
          () => schedulesBuilder.neq('status', 'archived'),
        ).thenAnswer((_) => schedulesBuilder);

        when(
          () => schedulesBuilder.order('version', ascending: false),
        ).thenAnswer((_) => schedulesBuilder);

        when(
          () => schedulesBuilder.order('id', ascending: false),
        ).thenAnswer((_) => schedulesBuilder);
      }

      void stubAvailabilityQuery(List<Map<String, dynamic>> availability) {
        availabilityBuilder = MockPostgrestFilterBuilder(availability);

        when(
          () => supabaseClient.from('doctor_availability'),
        ).thenAnswer((_) => availabilityQuery);

        when(
          () => availabilityQuery.select(availabilityColumns),
        ).thenAnswer((_) => availabilityBuilder);

        when(
          () => availabilityBuilder.inFilter('schedule_id', ['schedule-2']),
        ).thenAnswer((_) => availabilityBuilder);

        when(
          () => availabilityBuilder.order('work_date'),
        ).thenAnswer((_) => availabilityBuilder);

        when(
          () => availabilityBuilder.order('start_time'),
        ).thenAnswer((_) => availabilityBuilder);
      }

      test(
        'returns doctors with their latest schedule and availability',
        () async {
          // Arrange
          stubDoctorQuery([
            {'id': 'doctor-1', 'full_name': 'Ahmed', 'is_active': true},
            {'id': 'doctor-2', 'full_name': 'Mohamed', 'is_active': false},
          ]);

          stubScheduleQuery([
            {
              'id': 'schedule-2',
              'doctor_id': 'doctor-1',
              'month_start': '2026-11-01',
              'status': 'published',
              'version': 2,
            },
            {
              'id': 'schedule-1',
              'doctor_id': 'doctor-1',
              'month_start': '2026-11-01',
              'status': 'draft',
              'version': 1,
            },
          ]);

          stubAvailabilityQuery([
            {
              'id': 'availability-1',
              'schedule_id': 'schedule-2',
              'doctor_id': 'doctor-1',
              'medical_service_id': 'service-1',
              'work_date': '2026-11-15',
              'shift': 'morning',
              'start_time': '09:00:00',
              'end_time': '13:00:00',
              'slot_duration_minutes': 30,
            },
          ]);

          // Act
          final result = await repository.getMonthlySchedule(
            month: DateTime(2026, 11, 20),
          );

          // Assert
          expect(result, isA<AppSuccess<List<MonthlyDoctorSchedule>>>());

          final doctors =
              (result as AppSuccess<List<MonthlyDoctorSchedule>>).value;

          expect(doctors, hasLength(2));

          // First doctor.
          expect(doctors[0].doctorId, 'doctor-1');
          expect(doctors[0].doctorName, 'Ahmed');
          expect(doctors[0].isActive, isTrue);

          // Latest schedule.
          expect(doctors[0].scheduleId, 'schedule-2');
          expect(doctors[0].scheduleVersion, 2);
          expect(doctors[0].isPublished, isTrue);

          // Availability.
          expect(doctors[0].availabilityCount, 1);
          expect(doctors[0].availability.first.id, 'availability-1');

          // Second doctor has no schedule.
          expect(doctors[1].doctorId, 'doctor-2');
          expect(doctors[1].hasSchedule, isFalse);
          expect(doctors[1].availabilityCount, 0);

          // Verify database queries.
          verify(() => supabaseClient.from('doctors')).called(1);

          verify(() => supabaseClient.from('doctor_schedules')).called(1);

          verify(() => supabaseClient.from('doctor_availability')).called(1);
        },
      );

      test(
        'returns all doctors without schedules when no schedules exist',
        () async {
          // Arrange
          stubDoctorQuery([
            {'id': 'doctor-1', 'full_name': 'Ahmed', 'is_active': true},
          ]);

          stubScheduleQuery([]);

          // Act
          final result = await repository.getMonthlySchedule(
            month: DateTime(2026, 11),
          );

          // Assert
          expect(result, isA<AppSuccess<List<MonthlyDoctorSchedule>>>());

          final doctors =
              (result as AppSuccess<List<MonthlyDoctorSchedule>>).value;

          expect(doctors, hasLength(1));
          expect(doctors.first.doctorId, 'doctor-1');
          expect(doctors.first.hasSchedule, isFalse);
          expect(doctors.first.availability, isEmpty);

          // Availability query should not execute.
          verifyNever(() => supabaseClient.from('doctor_availability'));
        },
      );
    });
  });
}
