import 'dart:convert';

import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_schedule_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/repository/schedule_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late SupabaseClient client;
  late ScheduleRepository repository;

  final requests = <http.Request>[];

  setUp(() {
    requests.clear();
  });

  tearDown(() {
    client.dispose();
  });

  group('getDoctorServices', () {
    test('returns doctor services when the request succeeds', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([
            {
              'medical_service_id': 'service-1',
              'medical_services': {
                'id': 'service-1',
                'name': 'Cardiology',
                'is_active': true,
              },
            },
            {
              'medical_service_id': 'service-2',
              'medical_services': {
                'id': 'service-2',
                'name': 'Neurology',
                'is_active': true,
              },
            },
          ]),
          request: request,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getDoctorServices('doctor-1');

      expect(result, hasLength(2));
      expect(result.first, isA<DoctorServiceModel>());

      expect(result[0].medicalServiceId, 'service-1');
      expect(result[0].name, 'Cardiology');
      expect(result[0].isActive, isTrue);

      expect(result[1].medicalServiceId, 'service-2');
      expect(result[1].name, 'Neurology');
      expect(result[1].isActive, isTrue);

      expect(requests, hasLength(1));
      expect(requests.first.url.path, '/rest/v1/doctor_services');
      expect(requests.first.url.queryParameters['doctor_id'], 'eq.doctor-1');
      expect(
        requests.first.url.queryParameters['medical_services.is_active'],
        'eq.true',
      );
    });

    test('returns an empty list when no services are found', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([]),
          request: request,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getDoctorServices('doctor-1');

      expect(result, isEmpty);
      expect(requests, hasLength(1));
    });
  });

  group('getScheduleForMonth', () {
    final scheduleJson = {
      'id': 'schedule-1',
      'doctor_id': 'doctor-1',
      'month_start': '2026-10-01',
      'version': 2,
      'status': 'published',
      'created_by': 'admin-1',
      'published_at': '2026-09-25T10:00:00.000',
      'created_at': '2026-09-20T08:00:00.000',
      'updated_at': '2026-09-25T10:00:00.000',
    };

    test('returns the latest schedule for the requested month', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([scheduleJson]),
          request: request,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getScheduleForMonth(
        doctorId: 'doctor-1',
        month: DateTime(2026, 10, 20),
      );

      expect(result, isA<DoctorScheduleModel>());
      expect(result?.id, 'schedule-1');
      expect(result?.doctorId, 'doctor-1');
      expect(result?.monthStart, DateTime(2026, 10, 1));
      expect(result?.version, 2);
      expect(result?.isPublished, isTrue);

      expect(requests, hasLength(1));

      final request = requests.first;
      expect(request.url.path, '/rest/v1/doctor_schedules');
      expect(request.url.queryParameters['doctor_id'], 'eq.doctor-1');
      expect(request.url.queryParameters['month_start'], 'eq.2026-10-01');
      expect(request.url.queryParameters['status'], 'neq.archived');
      expect(request.url.queryParameters['limit'], '1');
      expect(request.url.queryParameters['order'], 'version.desc.nullslast');
    });

    test('returns null when no schedule is found', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([]),
          request: request,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getScheduleForMonth(
        doctorId: 'doctor-1',
        month: DateTime(2026, 10, 20),
      );

      expect(result, isNull);
      expect(requests, hasLength(1));
    });
  });

  group('getAvailabilityForSchedule', () {
    final availabilityJson = [
      {
        'id': 'availability-1',
        'schedule_id': 'schedule-1',
        'doctor_id': 'doctor-1',
        'medical_service_id': 'service-1',
        'work_date': '2026-10-05',
        'shift': 'morning',
        'start_time': '08:00:00',
        'end_time': '12:00:00',
        'slot_duration_minutes': 30,
      },
    ];

    test('returns availability rows for the requested schedule', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode(availabilityJson),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getAvailabilityForSchedule('schedule-1');

      expect(result, hasLength(1));
      expect(result.first, isA<ScheduleAvailabilityModel>());
      expect(result.first.id, 'availability-1');
      expect(result.first.scheduleId, 'schedule-1');
      expect(result.first.doctorId, 'doctor-1');
      expect(result.first.medicalServiceId, 'service-1');
      expect(result.first.workDate, DateTime(2026, 10, 5));
      expect(result.first.slotDurationMinutes, 30);

      expect(requests, hasLength(1));
      expect(requests.first.url.path, '/rest/v1/doctor_availability');
      expect(
        requests.first.url.queryParameters['schedule_id'],
        'eq.schedule-1',
      );
      expect(
        requests.first.url.queryParameters['order'],
        'work_date.desc.nullslast',
      );
    });

    test('returns an empty list when no availability is found', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([]),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getAvailabilityForSchedule('schedule-1');

      expect(result, isEmpty);
      expect(requests, hasLength(1));
    });
  });

  group('saveDraft', () {
    test('saves the draft and returns the schedule id', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode('schedule-1'),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final availabilityRows = [
        ScheduleAvailabilityModel(
          id: 'availability-1',
          scheduleId: 'schedule-1',
          doctorId: 'doctor-1',
          medicalServiceId: 'service-1',
          workDate: DateTime(2026, 10, 5),
          shift: 'morning',
          startTime: '08:00:00',
          endTime: '12:00:00',
          slotDurationMinutes: 30,
        ),
      ];

      final result = await repository.saveDraft(
        doctorId: 'doctor-1',
        month: DateTime(2026, 10, 20),
        availabilityRows: availabilityRows,
      );

      expect(result, 'schedule-1');
      expect(requests, hasLength(1));

      final request = requests.first;
      expect(request.method, 'POST');
      expect(request.url.path, '/rest/v1/rpc/save_doctor_schedule_draft');

      final body = jsonDecode(request.body) as Map<String, dynamic>;

      expect(body['p_doctor_id'], 'doctor-1');
      expect(body['p_month_start'], '2026-10-01');
      expect(body['p_availability_rows'], isA<List>());

      final rows = body['p_availability_rows'] as List;
      expect(rows, hasLength(1));
      expect(rows.first['medical_service_id'], 'service-1');
      expect(rows.first['work_date'], '2026-10-05');
      expect(rows.first['slot_duration_minutes'], 30);
    });

    test('throws when the RPC does not return a schedule id', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode(null),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await expectLater(
        repository.saveDraft(
          doctorId: 'doctor-1',
          month: DateTime(2026, 10, 20),
          availabilityRows: [],
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('publishSchedule', () {
    test('publishes the schedule and returns its id', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode('schedule-1'),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await repository.publishSchedule('schedule-1');
      expect(requests, hasLength(1));

      final request = requests.first;
      expect(request.method, 'POST');
      expect(request.url.path, '/rest/v1/rpc/publish_doctor_schedule');

      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['p_schedule_id'], 'schedule-1');
    });

    test('throws when the returned schedule id does not match', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode('another-schedule'),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await expectLater(
        repository.publishSchedule('schedule-1'),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('updatePublishedAvailability', () {
    test('updates published availability successfully', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode('availability-1'),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await repository.updatePublishedAvailability(
        availabilityId: 'availability-1',
        medicalServiceId: 'service-2',
        workDate: DateTime(2026, 10, 6),
        shift: 'evening',
        startTime: '16:00:00',
        endTime: '20:00:00',
      );

      expect(requests, hasLength(1));

      final request = requests.first;
      expect(request.method, 'POST');
      expect(
        request.url.path,
        '/rest/v1/rpc/update_published_doctor_availability',
      );

      final body = jsonDecode(request.body) as Map<String, dynamic>;

      expect(body['p_availability_id'], 'availability-1');
      expect(body['p_medical_service_id'], 'service-2');
      expect(body['p_work_date'], '2026-10-06');
      expect(body['p_shift'], 'evening');
      expect(body['p_start_time'], '16:00:00');
      expect(body['p_end_time'], '20:00:00');
      expect(body['p_slot_duration_minutes'], 30);
    });

    test('throws when the returned availability id does not match', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode('another-availability'),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await expectLater(
        repository.updatePublishedAvailability(
          availabilityId: 'availability-1',
          medicalServiceId: 'service-2',
          workDate: DateTime(2026, 10, 6),
          shift: 'evening',
          startTime: '16:00:00',
          endTime: '20:00:00',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('addPublishedAvailability', () {
    test('adds availability and returns the new availability id', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode('availability-2'),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.addPublishedAvailability(
        scheduleId: 'schedule-1',
        doctorId: 'doctor-1',
        medicalServiceId: 'service-1',
        workDate: DateTime(2026, 10, 7),
        shift: 'morning',
        startTime: '08:00:00',
        endTime: '12:00:00',
      );

      expect(result, 'availability-2');
      expect(requests, hasLength(1));

      final request = requests.first;
      expect(request.method, 'POST');
      expect(
        request.url.path,
        '/rest/v1/rpc/add_published_doctor_availability',
      );

      final body = jsonDecode(request.body) as Map<String, dynamic>;

      expect(body['p_schedule_id'], 'schedule-1');
      expect(body['p_doctor_id'], 'doctor-1');
      expect(body['p_medical_service_id'], 'service-1');
      expect(body['p_work_date'], '2026-10-07');
      expect(body['p_shift'], 'morning');
      expect(body['p_start_time'], '08:00:00');
      expect(body['p_end_time'], '12:00:00');
      expect(body['p_slot_duration_minutes'], 30);
    });

    test('throws when the RPC does not return an availability id', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode(null),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await expectLater(
        repository.addPublishedAvailability(
          scheduleId: 'schedule-1',
          doctorId: 'doctor-1',
          medicalServiceId: 'service-1',
          workDate: DateTime(2026, 10, 7),
          shift: 'morning',
          startTime: '08:00:00',
          endTime: '12:00:00',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
  group('deletePublishedAvailability', () {
    test('deletes published availability successfully', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([
            {'id': 'availability-1'},
          ]),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await repository.deletePublishedAvailability('availability-1');

      expect(requests, hasLength(1));

      final request = requests.first;

      expect(request.method, 'DELETE');
      expect(request.url.path, '/rest/v1/doctor_availability');
      expect(request.url.queryParameters['id'], 'eq.availability-1');
      expect(request.headers['prefer'], contains('return=representation'));
    });

    test('throws StateError when no availability is deleted', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([]),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      await expectLater(
        repository.deletePublishedAvailability('availability-1'),
        throwsA(isA<StateError>()),
      );

      expect(requests, hasLength(1));
    });

    test(
      'throws PostgrestException when availability is linked to an appointment',
      () async {
        final mockHttpClient = MockClient((request) async {
          requests.add(request);

          return http.Response(
            jsonEncode({
              'code': '23503',
              'details': 'Key is still referenced from another table.',
              'hint': null,
              'message': 'Foreign key violation',
            }),
            409,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        });

        client = SupabaseClient(
          'https://example.supabase.co',
          'test-anon-key',
          httpClient: mockHttpClient,
        );

        repository = ScheduleRepository(client);

        await expectLater(
          repository.deletePublishedAvailability('availability-1'),
          throwsA(isA<PostgrestException>()),
        );

        expect(requests, hasLength(1));
      },
    );

    test(
      'throws PostgrestException when delete permission is denied',
      () async {
        final mockHttpClient = MockClient((request) async {
          requests.add(request);

          return http.Response(
            jsonEncode({
              'code': '42501',
              'details': null,
              'hint': null,
              'message': 'Permission denied',
            }),
            403,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        });

        client = SupabaseClient(
          'https://example.supabase.co',
          'test-anon-key',
          httpClient: mockHttpClient,
        );

        repository = ScheduleRepository(client);

        await expectLater(
          repository.deletePublishedAvailability('availability-1'),
          throwsA(isA<PostgrestException>()),
        );

        expect(requests, hasLength(1));
      },
    );
  });

  group('getClinicOperatingHours', () {
    test('returns clinic operating hours', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([
            {
              'day_of_week': 1,
              'shift': 'morning',
              'start_time': '08:00:00',
              'end_time': '12:00:00',
              'is_open': true,
            },
            {
              'day_of_week': 1,
              'shift': 'evening',
              'start_time': '16:00:00',
              'end_time': '20:00:00',
              'is_open': false,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getClinicOperatingHours();

      expect(result, hasLength(2));
      expect(result.first, isA<ClinicOperatingHoursModel>());

      expect(result[0].dayOfWeek, 1);
      expect(result[0].shift, 'morning');
      expect(result[0].startTime, '08:00:00');
      expect(result[0].endTime, '12:00:00');
      expect(result[0].isOpen, isTrue);

      expect(result[1].dayOfWeek, 1);
      expect(result[1].shift, 'evening');
      expect(result[1].isOpen, isFalse);

      expect(requests, hasLength(1));

      final request = requests.first;
      expect(request.url.path, '/rest/v1/clinic_operating_hours');
      expect(
        requests.first.url.queryParameters['order'],
        'day_of_week.desc.nullslast,shift.desc.nullslast',
      );
    });

    test('returns an empty list when no operating hours are found', () async {
      final mockHttpClient = MockClient((request) async {
        requests.add(request);

        return http.Response(
          jsonEncode([]),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });

      client = SupabaseClient(
        'https://example.supabase.co',
        'test-anon-key',
        httpClient: mockHttpClient,
      );

      repository = ScheduleRepository(client);

      final result = await repository.getClinicOperatingHours();

      expect(result, isEmpty);
      expect(requests, hasLength(1));
    });
  });
}
