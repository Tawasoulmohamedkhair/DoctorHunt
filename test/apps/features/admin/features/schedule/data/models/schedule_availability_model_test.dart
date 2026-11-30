import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/schedule_availability_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScheduleAvailabilityModel', () {
    final json = {
      'id': 'availability-1',
      'schedule_id': 'schedule-1',
      'doctor_id': 'doctor-1',
      'medical_service_id': 'service-1',
      'work_date': '2026-10-15',
      'shift': 'morning',
      'start_time': '08:00:00',
      'end_time': '12:00:00',
      'slot_duration_minutes': 30,
    };

    test('fromJson creates a model with correct values', () {
      final model = ScheduleAvailabilityModel.fromJson(json);

      expect(model.id, 'availability-1');
      expect(model.scheduleId, 'schedule-1');
      expect(model.doctorId, 'doctor-1');
      expect(model.medicalServiceId, 'service-1');
      expect(model.workDate, DateTime(2026, 10, 15));
      expect(model.shift, 'morning');
      expect(model.startTime, '08:00:00');
      expect(model.endTime, '12:00:00');
      expect(model.slotDurationMinutes, 30);
    });

    test('toJson returns only fields required for saving', () {
      final model = ScheduleAvailabilityModel.fromJson(json);

      expect(model.toJson(), {
        'medical_service_id': 'service-1',
        'work_date': '2026-10-15',
        'shift': 'morning',
        'start_time': '08:00:00',
        'end_time': '12:00:00',
        'slot_duration_minutes': 30,
      });
    });

    test('toJson formats date with leading zeros', () {
      final model = ScheduleAvailabilityModel(
        id: 'availability-2',
        scheduleId: 'schedule-1',
        doctorId: 'doctor-1',
        medicalServiceId: 'service-1',
        workDate: DateTime(2026, 1, 5),
        shift: 'evening',
        startTime: '16:00:00',
        endTime: '20:00:00',
        slotDurationMinutes: 30,
      );

      expect(model.toJson()['work_date'], '2026-01-05');
    });

    test('models with the same properties are equal', () {
      final first = ScheduleAvailabilityModel.fromJson(json);
      final second = ScheduleAvailabilityModel.fromJson(json);

      expect(first, equals(second));
    });
  });
}
