import 'dart:async';

import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilder extends Mock
    implements PostgrestFilterBuilder<PostgrestList> {
  MockPostgrestFilterBuilder(this.response);

  final Future<PostgrestList> response;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestList value) onValue, {
    Function? onError,
  }) {
    return response.then<R>(onValue, onError: onError);
  }
}

class MockPostgrestNullableMapBuilder extends Mock
    implements PostgrestTransformBuilder<PostgrestMap?> {
  MockPostgrestNullableMapBuilder(this.response);

  final Future<PostgrestMap?> response;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestMap? value) onValue, {
    Function? onError,
  }) {
    return response.then<R>(onValue, onError: onError);
  }
}

class MockPostgrestMapBuilder extends Mock
    implements PostgrestTransformBuilder<PostgrestMap> {
  MockPostgrestMapBuilder(this.response);

  final Future<PostgrestMap> response;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(PostgrestMap value) onValue, {
    Function? onError,
  }) {
    return response.then<R>(onValue, onError: onError);
  }
}

void main() {
  late MockSupabaseClient supabaseClient;
  late MockSupabaseQueryBuilder queryBuilder;
  late MockPostgrestFilterBuilder filterBuilder;
  late MockPostgrestNullableMapBuilder nullableMapBuilder;
  late MockPostgrestMapBuilder mapBuilder;
  late DoctorRepository repository;

  final doctorResponse = <String, dynamic>{
    'id': 'doctor-1',
    'full_name': 'Dr. Ahmed',
    'specialty_id': 'specialty-1',
    'image_url': 'https://example.com/doctor.png',
    'rating': 4.8,
    'reviews_count': 25,
    'fee': 100.0,
    'is_active': true,
    'specialties': {'id': 'specialty-1', 'name': 'Cardiology'},
  };

  void configureListBuilder(Future<PostgrestList> response) {
    filterBuilder = MockPostgrestFilterBuilder(response);

    when(() => queryBuilder.select(any())).thenAnswer((_) => filterBuilder);

    when(() => filterBuilder.eq(any(), any())).thenAnswer((_) => filterBuilder);

    when(
      () => filterBuilder.order(any(), ascending: any(named: 'ascending')),
    ).thenAnswer((_) => filterBuilder);

    when(() => filterBuilder.limit(any())).thenAnswer((_) => filterBuilder);
  }

  void configureNullableMapBuilder(Future<PostgrestMap?> response) {
    nullableMapBuilder = MockPostgrestNullableMapBuilder(response);

    when(
      () => filterBuilder.maybeSingle(),
    ).thenAnswer((_) => nullableMapBuilder);
  }

  void configureMapBuilder(Future<PostgrestMap> response) {
    mapBuilder = MockPostgrestMapBuilder(response);

    when(() => filterBuilder.single()).thenAnswer((_) => mapBuilder);
  }

  setUp(() {
    supabaseClient = MockSupabaseClient();
    queryBuilder = MockSupabaseQueryBuilder();

    repository = DoctorRepository(supabaseClient);

    when(() => supabaseClient.from(any())).thenAnswer((_) => queryBuilder);
    configureListBuilder(Future.value(<PostgrestMap>[]));

    configureNullableMapBuilder(Future.value(null));

    configureMapBuilder(Future.value(<String, dynamic>{}));
  });

  group('DoctorRepository', () {
    group('getClinicLocation', () {
      test('returns null when clinic location does not exist', () async {
        final result = await repository.getClinicLocation();

        expect(result, isNull);

        verify(() => supabaseClient.from('clinic_settings')).called(1);
      });

      test('returns clinic location when data exists', () async {
        configureNullableMapBuilder(
          Future.value({
            'location': 'Muscat',
            'latitude': 23.5880,
            'longitude': 58.3829,
          }),
        );

        final result = await repository.getClinicLocation();

        expect(result, isNotNull);
        expect(result!.location, 'Muscat');
        expect(result.latitude, 23.5880);
        expect(result.longitude, 58.3829);
      });
    });

    group('getDoctors', () {
      test('returns doctors ordered by creation date descending', () async {
        configureListBuilder(Future.value([doctorResponse]));

        final result = await repository.getDoctors();

        expect(result, hasLength(1));
        expect(result.first.id, 'doctor-1');
        expect(result.first.fullName, 'Dr. Ahmed');
        expect(result.first.specialtyName, 'Cardiology');

        verify(
          () => filterBuilder.order('created_at', ascending: false),
        ).called(1);
      });

      test('returns an empty list when no doctors exist', () async {
        final result = await repository.getDoctors();

        expect(result, isEmpty);
      });
    });

    group('getDoctorById', () {
      test('returns the requested doctor', () async {
        configureMapBuilder(Future.value(doctorResponse));

        final result = await repository.getDoctorById('doctor-1');

        expect(result.id, 'doctor-1');
        expect(result.fullName, 'Dr. Ahmed');
        expect(result.specialtyName, 'Cardiology');

        verify(() => filterBuilder.eq('id', 'doctor-1')).called(1);

        verify(() => filterBuilder.single()).called(1);
      });
    });

    group('getActiveDoctors', () {
      test('returns active doctors only', () async {
        configureListBuilder(Future.value([doctorResponse]));

        final result = await repository.getActiveDoctors();

        expect(result, hasLength(1));
        expect(result.first.isActive, isTrue);

        verify(() => filterBuilder.eq('is_active', true)).called(1);
      });

      test('returns an empty list when no active doctors exist', () async {
        final result = await repository.getActiveDoctors();

        expect(result, isEmpty);
      });
    });

    group('getActiveDoctorsResult', () {
      test('returns AppSuccess when loading doctors succeeds', () async {
        configureListBuilder(Future.value([doctorResponse]));

        final result = await repository.getActiveDoctorsResult();

        expect(result, isA<AppSuccess<List<DoctorModel>>>());
      });

      test('returns AppError when loading doctors fails', () async {
        configureListBuilder(
          Future<PostgrestList>.error(Exception('Failed to load doctors')),
        );

        final result = await repository.getActiveDoctorsResult();

        expect(result, isA<AppError<List<DoctorModel>>>());
      });
    });

    group('getDoctorServices', () {
      test('returns only active services with valid names', () async {
        configureListBuilder(
          Future.value([
            {
              'medical_services': {'name': 'Consultation', 'is_active': true},
            },
            {
              'medical_services': {'name': 'Dental Care', 'is_active': false},
            },
            {
              'medical_services': {'name': '', 'is_active': true},
            },
            {'medical_services': null},
            {
              'medical_services': {'name': 'Laboratory', 'is_active': true},
            },
          ]),
        );

        final result = await repository.getDoctorServices('doctor-1');

        expect(result, ['Consultation', 'Laboratory']);

        verify(() => filterBuilder.eq('doctor_id', 'doctor-1')).called(1);
      });

      test('returns an empty list when no services exist', () async {
        final result = await repository.getDoctorServices('doctor-1');

        expect(result, isEmpty);
      });
    });

    group('getDoctorReviews', () {
      test('returns reviews with patient information', () async {
        configureListBuilder(
          Future.value([
            {
              'id': 'review-1',
              'appointment_id': 'appointment-1',
              'patient_id': 'patient-1',
              'doctor_id': 'doctor-1',
              'rating': 5,
              'comment': 'Excellent doctor',
              'created_at': '2026-01-01T10:00:00Z',
              'patients': {
                'user_id': 'patient-1',
                'users': {
                  'full_name': 'Mohamed',
                  'avatar_url': 'https://example.com/avatar.png',
                },
              },
            },
          ]),
        );

        final result = await repository.getDoctorReviews('doctor-1');

        expect(result, hasLength(1));
        expect(result.first.id, 'review-1');
        expect(result.first.patientName, 'Mohamed');
        expect(result.first.patientAvatarUrl, 'https://example.com/avatar.png');
        verify(() => filterBuilder.eq('doctor_id', 'doctor-1')).called(1);

        verify(
          () => filterBuilder.order('created_at', ascending: false),
        ).called(1);

        verify(() => filterBuilder.limit(10)).called(1);
      });

      test('uses the provided limit', () async {
        configureListBuilder(Future.value(<PostgrestMap>[]));

        await repository.getDoctorReviews('doctor-1', limit: 5);

        verify(() => filterBuilder.limit(5)).called(1);
      });

      test('returns an empty list when no reviews exist', () async {
        final result = await repository.getDoctorReviews('doctor-1');

        expect(result, isEmpty);
      });
    });
  });
}
