
import 'package:doctor_hunt/apps/features/admin/features/doctor/data/models/medical_service_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = MedicalServiceModel(
    id: 'service-1',
    specialtyId: 'specialty-1',
    name: 'Acne & Skin Conditions',
    isActive: true,
  );

  group('MedicalServiceModel', () {
    group('constructor', () {
      test('creates a model with the provided values', () {
        expect(service.id, 'service-1');
        expect(service.specialtyId, 'specialty-1');
        expect(service.name, 'Acne & Skin Conditions');
        expect(service.isActive, isTrue);
      });
    });

    group('fromMap', () {
      test('creates a model from a valid map', () {
        final model = MedicalServiceModel.fromMap({
          'id': 'service-1',
          'specialty_id': 'specialty-1',
          'name': 'Acne & Skin Conditions',
          'is_active': true,
        });

        expect(model, service);
      });

      test('creates a model when the service is inactive', () {
        final model = MedicalServiceModel.fromMap({
          'id': 'service-2',
          'specialty_id': 'specialty-2',
          'name': 'Cardiac Consultation',
          'is_active': false,
        });

        expect(model.id, 'service-2');
        expect(model.specialtyId, 'specialty-2');
        expect(model.name, 'Cardiac Consultation');
        expect(model.isActive, isFalse);
      });
    });

    group('copyWith', () {
      test('updates only the provided fields', () {
        final updated = service.copyWith(
          name: 'Updated Medical Service',
          isActive: false,
        );

        expect(updated.id, service.id);
        expect(updated.specialtyId, service.specialtyId);
        expect(updated.name, 'Updated Medical Service');
        expect(updated.isActive, isFalse);
      });

      test('preserves all values when no arguments are provided', () {
        final copied = service.copyWith();

        expect(copied, service);
      });

      test('allows updating the id and specialty id', () {
        final updated = service.copyWith(
          id: 'service-2',
          specialtyId: 'specialty-2',
        );

        expect(updated.id, 'service-2');
        expect(updated.specialtyId, 'specialty-2');
        expect(updated.name, service.name);
        expect(updated.isActive, service.isActive);
      });
    });

    group('Equatable', () {
      test('considers models with the same values equal', () {
        const anotherService = MedicalServiceModel(
          id: 'service-1',
          specialtyId: 'specialty-1',
          name: 'Acne & Skin Conditions',
          isActive: true,
        );

        expect(service, anotherService);
        expect(service.hashCode, anotherService.hashCode);
      });

      test('considers models with different values unequal', () {
        final anotherService = service.copyWith(
          name: 'Different Service',
        );

        expect(service, isNot(anotherService));
      });
    });
  });
}
