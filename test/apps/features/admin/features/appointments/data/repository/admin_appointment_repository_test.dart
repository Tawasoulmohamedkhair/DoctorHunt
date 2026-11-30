import 'dart:async';

import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/repository/admin_appointment_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestListFilterBuilder extends Mock
    implements PostgrestFilterBuilder<PostgrestList> {
  MockPostgrestListFilterBuilder(this.result);

  final PostgrestList result;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) {
    return Future<PostgrestList>.value(
      result,
    ).then<R>(onValue, onError: onError);
  }
}

class MockPostgrestSingleFilterBuilder extends Mock
    implements PostgrestFilterBuilder<Map<String, dynamic>?> {
  MockPostgrestSingleFilterBuilder(this.result);

  final Map<String, dynamic>? result;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(Map<String, dynamic>? value) onValue, {
    Function? onError,
  }) {
    return Future<Map<String, dynamic>?>.value(
      result,
    ).then<R>(onValue, onError: onError);
  }
}

class MockPostgrestRpcFilterBuilder extends Mock
    implements PostgrestFilterBuilder<dynamic> {
  MockPostgrestRpcFilterBuilder(this.result);

  final dynamic result;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(dynamic value) onValue, {
    Function? onError,
  }) {
    return Future<dynamic>.value(result).then<R>(onValue, onError: onError);
  }
}

void main() {
  late MockSupabaseClient supabaseClient;
  late MockSupabaseQueryBuilder queryBuilder;
  late AdminAppointmentRepository repository;

  const appointmentId = 'appointment-1';

  final appointmentJson = <String, dynamic>{
    'id': appointmentId,
    'patient_id': 'patient-1',
    'availability_id': 'availability-1',
    'appointment_time': '10:00:00',
    'fee_at_booking': 25.0,
    'status': 'upcoming',
    'created_at': '2026-11-14T10:00:00Z',
    'patients': {
      'user_id': 'patient-1',
      'users': {
        'id': 'patient-1',
        'full_name': 'Ahmed Mohamed',
        'email': 'ahmed@example.com',
        'phone': '123456789',
        'avatar_url': 'https://example.com/patient.png',
      },
    },
    'doctor_availability': {
      'work_date': '2026-11-20',
      'shift': 'morning',
      'start_time': '09:00:00',
      'end_time': '13:00:00',
      'doctors': {
        'id': 'doctor-1',
        'full_name': 'Dr. Sara',
        'image_url': 'https://example.com/doctor.png',
        'specialties': {'name': 'Cardiology'},
      },
      'medical_services': {'id': 'service-1', 'name': 'Consultation'},
    },
  };

  setUp(() {
    supabaseClient = MockSupabaseClient();
    queryBuilder = MockSupabaseQueryBuilder();

    repository = AdminAppointmentRepository(supabaseClient);
  });

  void arrangeFromAppointments() {
    when(
      () => supabaseClient.from('appointments'),
    ).thenAnswer((_) => queryBuilder);
  }

  group('AdminAppointmentRepository', () {
    group('getAdminAppointments', () {
      test('returns appointments when request succeeds', () async {
        final builder = MockPostgrestListFilterBuilder([appointmentJson]);

        arrangeFromAppointments();

        when(() => queryBuilder.select(any())).thenAnswer((_) => builder);

        when(
          () => builder.order('created_at', ascending: false),
        ).thenAnswer((_) => builder);

        final result = await repository.getAdminAppointments();

        expect(result, hasLength(1));
        expect(result.first, isA<AdminAppointmentDetailsModel>());
        expect(result.first.id, appointmentId);
        expect(result.first.status, 'upcoming');
        expect(result.first.patient.fullName, 'Ahmed Mohamed');
        expect(result.first.doctor.fullName, 'Dr. Sara');
        expect(result.first.doctor.specialtyName, 'Cardiology');
        expect(result.first.serviceName, 'Consultation');

        verify(() => supabaseClient.from('appointments')).called(1);

        verify(() => builder.order('created_at', ascending: false)).called(1);
      });

      test('returns empty list when no appointments exist', () async {
        final builder = MockPostgrestListFilterBuilder([]);

        arrangeFromAppointments();

        when(() => queryBuilder.select(any())).thenAnswer((_) => builder);

        when(
          () => builder.order('created_at', ascending: false),
        ).thenAnswer((_) => builder);

        final result = await repository.getAdminAppointments();

        expect(result, isEmpty);
      });

      test('throws exception when request fails', () async {
        when(
          () => supabaseClient.from('appointments'),
        ).thenThrow(Exception('Database error'));

        expect(
          () => repository.getAdminAppointments(),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('getAppointmentById', () {
      test('returns appointment when it exists', () async {
        final listBuilder = MockPostgrestListFilterBuilder([appointmentJson]);

        final singleBuilder = MockPostgrestSingleFilterBuilder(appointmentJson);

        arrangeFromAppointments();

        when(() => queryBuilder.select(any())).thenAnswer((_) => listBuilder);

        when(
          () => listBuilder.eq('id', appointmentId),
        ).thenAnswer((_) => listBuilder);

        when(() => listBuilder.maybeSingle()).thenAnswer((_) => singleBuilder);

        final result = await repository.getAppointmentById(appointmentId);

        expect(result, isNotNull);
        expect(result, isA<AdminAppointmentDetailsModel>());
        expect(result!.id, appointmentId);
        expect(result.patient.fullName, 'Ahmed Mohamed');
        expect(result.doctor.fullName, 'Dr. Sara');

        verify(() => listBuilder.eq('id', appointmentId)).called(1);

        verify(() => listBuilder.maybeSingle()).called(1);
      });

      test('returns null when appointment does not exist', () async {
        final listBuilder = MockPostgrestListFilterBuilder([]);

        final singleBuilder = MockPostgrestSingleFilterBuilder(null);

        arrangeFromAppointments();

        when(() => queryBuilder.select(any())).thenAnswer((_) => listBuilder);

        when(
          () => listBuilder.eq('id', appointmentId),
        ).thenAnswer((_) => listBuilder);

        when(() => listBuilder.maybeSingle()).thenAnswer((_) => singleBuilder);

        final result = await repository.getAppointmentById(appointmentId);

        expect(result, isNull);
      });

      test('throws exception when request fails', () async {
        when(
          () => supabaseClient.from('appointments'),
        ).thenThrow(Exception('Database error'));

        expect(
          () => repository.getAppointmentById(appointmentId),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('cancelAppointment', () {
      test('calls admin_cancel_appointment RPC successfully', () async {
        final builder = MockPostgrestRpcFilterBuilder(null);

        when(
          () => supabaseClient.rpc<dynamic>(
            'admin_cancel_appointment',
            params: {'p_appointment_id': appointmentId},
          ),
        ).thenAnswer((_) => builder);

        await expectLater(
          repository.cancelAppointment(appointmentId),
          completes,
        );

        verify(
          () => supabaseClient.rpc<dynamic>(
            'admin_cancel_appointment',
            params: {'p_appointment_id': appointmentId},
          ),
        ).called(1);
      });

      test('throws exception when RPC fails', () async {
        when(
          () => supabaseClient.rpc<dynamic>(
            'admin_cancel_appointment',
            params: {'p_appointment_id': appointmentId},
          ),
        ).thenThrow(Exception('RPC error'));

        expect(
          () => repository.cancelAppointment(appointmentId),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('completeAppointment', () {
      test('calls admin_complete_appointment RPC successfully', () async {
        final builder = MockPostgrestRpcFilterBuilder(null);

        when(
          () => supabaseClient.rpc<dynamic>(
            'admin_complete_appointment',
            params: {'p_appointment_id': appointmentId},
          ),
        ).thenAnswer((_) => builder);

        await expectLater(
          repository.completeAppointment(appointmentId),
          completes,
        );

        verify(
          () => supabaseClient.rpc<dynamic>(
            'admin_complete_appointment',
            params: {'p_appointment_id': appointmentId},
          ),
        ).called(1);
      });

      test('throws exception when RPC fails', () async {
        when(
          () => supabaseClient.rpc<dynamic>(
            'admin_complete_appointment',
            params: {'p_appointment_id': appointmentId},
          ),
        ).thenThrow(Exception('RPC error'));

        expect(
          () => repository.completeAppointment(appointmentId),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}
