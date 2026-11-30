import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_schedule_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DoctorScheduleModel', () {
    final json = {
      'id': 'schedule-1',
      'doctor_id': 'doctor-1',
      'month_start': '2026-10-01T00:00:00.000',
      'version': 1,
      'status': 'draft',
      'created_by': 'admin-1',
      'published_at': '2026-09-25T10:00:00.000',
      'created_at': '2026-09-20T08:00:00.000',
      'updated_at': '2026-09-21T09:00:00.000',
    };

    test('fromJson creates a model with correct values', () {
      final model = DoctorScheduleModel.fromJson(json);

      expect(model.id, 'schedule-1');
      expect(model.doctorId, 'doctor-1');
      expect(model.monthStart, DateTime(2026, 10, 1));
      expect(model.version, 1);
      expect(model.status, 'draft');
      expect(model.createdBy, 'admin-1');
      expect(model.publishedAt, DateTime(2026, 9, 25, 10));
      expect(model.createdAt, DateTime(2026, 9, 20, 8));
      expect(model.updatedAt, DateTime(2026, 9, 21, 9));
    });

    test('fromJson handles nullable fields', () {
      final model = DoctorScheduleModel.fromJson({
        ...json,
        'created_by': null,
        'published_at': null,
      });

      expect(model.createdBy, isNull);
      expect(model.publishedAt, isNull);
    });

    test('isDraft returns true when status is draft', () {
      final model = DoctorScheduleModel.fromJson(json);

      expect(model.isDraft, isTrue);
      expect(model.isPublished, isFalse);
    });

    test('isPublished returns true when status is published', () {
      final model = DoctorScheduleModel.fromJson({
        ...json,
        'status': 'published',
      });

      expect(model.isPublished, isTrue);
      expect(model.isDraft, isFalse);
    });

    test('models with the same properties are equal', () {
      final first = DoctorScheduleModel.fromJson(json);
      final second = DoctorScheduleModel.fromJson(json);

      expect(first, equals(second));
    });
  });
}
