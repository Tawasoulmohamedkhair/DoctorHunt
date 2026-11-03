
import 'dart:io';

import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/specialty_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/data/models/medical_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/doctorform_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DoctorModel createDoctor({
    String id = 'doctor-1',
    String fullName = 'Ahmed Mohamed',
  }) {
    return DoctorModel(
      id: id,
      fullName: fullName,
      specialtyId: 'specialty-1',
      specialtyName: 'Cardiology',
      rating: 4.5,
      reviewsCount: 20,
      fee: 15.0,
      isActive: true,
    );
  }

  group('DoctorFormState', () {
    group('constructor', () {
      test('uses the correct default values', () {
        const state = DoctorFormState();

        expect(state.status, DoctorFormStatus.initial);
        expect(state.doctor, isNull);
        expect(state.specialties, isEmpty);
        expect(state.selectedSpecialtyId, isNull);
        expect(state.selectedImageFile, isNull);
        expect(state.imageExtension, isNull);
        expect(state.isActive, isTrue);
        expect(state.errorMessage, isNull);
        expect(state.medicalServices, isEmpty);
        expect(state.selectedMedicalServiceIds, isEmpty);
        expect(state.isLoadingMedicalServices, isFalse);
      });

      test('accepts custom values', () {
        final doctor = createDoctor();
        final imageFile = File('test/assets/doctor.png');
        final medicalServices = <MedicalServiceModel>[];
        final selectedServiceIds = ['service-1', 'service-2'];

        final state = DoctorFormState(
          status: DoctorFormStatus.ready,
          doctor: doctor,
          selectedSpecialtyId: 'specialty-1',
          selectedImageFile: imageFile,
          imageExtension: 'png',
          isActive: false,
          errorMessage: 'Test error',
          medicalServices: medicalServices,
          selectedMedicalServiceIds: selectedServiceIds,
          isLoadingMedicalServices: true,
        );

        expect(state.status, DoctorFormStatus.ready);
        expect(state.doctor, doctor);
        expect(state.selectedSpecialtyId, 'specialty-1');
        expect(state.selectedImageFile, imageFile);
        expect(state.imageExtension, 'png');
        expect(state.isActive, isFalse);
        expect(state.errorMessage, 'Test error');
        expect(state.medicalServices, medicalServices);
        expect(state.selectedMedicalServiceIds, selectedServiceIds);
        expect(state.isLoadingMedicalServices, isTrue);
      });
    });

    group('copyWith', () {
      test('updates provided fields and preserves the others', () {
        final doctor = createDoctor();
        final imageFile = File('test/assets/doctor.png');
        final serviceIds = ['service-1'];

        final original = DoctorFormState(
          status: DoctorFormStatus.loading,
          doctor: doctor,
          selectedSpecialtyId: 'specialty-1',
          selectedImageFile: imageFile,
          imageExtension: 'png',
          isActive: true,
          errorMessage: 'Previous error',
          selectedMedicalServiceIds: serviceIds,
          isLoadingMedicalServices: true,
        );

        final updated = original.copyWith(
          status: DoctorFormStatus.saving,
          isActive: false,
          errorMessage: 'New error',
          isLoadingMedicalServices: false,
        );

        expect(updated.status, DoctorFormStatus.saving);
        expect(updated.doctor, doctor);
        expect(updated.selectedSpecialtyId, 'specialty-1');
        expect(updated.selectedImageFile, imageFile);
        expect(updated.imageExtension, 'png');
        expect(updated.isActive, isFalse);
        expect(updated.errorMessage, 'New error');
        expect(updated.selectedMedicalServiceIds, serviceIds);
        expect(updated.isLoadingMedicalServices, isFalse);
      });

      test('updates doctor', () {
        final original = DoctorFormState(
          doctor: createDoctor(),
        );

        final newDoctor = createDoctor(
          id: 'doctor-2',
          fullName: 'Sara Ali',
        );

        final updated = original.copyWith(doctor: newDoctor);

        expect(updated.doctor, newDoctor);
      });

      test('updates selected image file and extension', () {
        final imageFile = File('test/assets/new_doctor.png');

        final updated = const DoctorFormState().copyWith(
          selectedImageFile: imageFile,
          imageExtension: 'png',
        );

        expect(updated.selectedImageFile, imageFile);
        expect(updated.imageExtension, 'png');
      });

      test('updates medical services and selected service IDs', () {
        final medicalServices = <MedicalServiceModel>[];
        final serviceIds = ['service-1', 'service-2'];

        final updated = const DoctorFormState().copyWith(
          medicalServices: medicalServices,
          selectedMedicalServiceIds: serviceIds,
        );

        expect(updated.medicalServices, medicalServices);
        expect(updated.selectedMedicalServiceIds, serviceIds);
      });

      test('clears doctor when clearDoctor is true', () {
        final original = DoctorFormState(
          doctor: createDoctor(),
        );

        final updated = original.copyWith(clearDoctor: true);

        expect(updated.doctor, isNull);
      });

      test('clears selected specialty ID', () {
        final original = DoctorFormState(
          selectedSpecialtyId: 'specialty-1',
        );

        final updated = original.copyWith(
          clearSelectedSpecialtyId: true,
        );

        expect(updated.selectedSpecialtyId, isNull);
      });

      test('clears selected image file', () {
        final original = DoctorFormState(
          selectedImageFile: File('test/assets/doctor.png'),
        );

        final updated = original.copyWith(
          clearSelectedImageFile: true,
        );

        expect(updated.selectedImageFile, isNull);
      });

      test('clears image extension', () {
        final original = DoctorFormState(
          imageExtension: 'png',
        );

        final updated = original.copyWith(
          clearImageExtension: true,
        );

        expect(updated.imageExtension, isNull);
      });

      test('clears error message', () {
        final original = DoctorFormState(
          errorMessage: 'Test error',
        );

        final updated = original.copyWith(
          clearErrorMessage: true,
        );

        expect(updated.errorMessage, isNull);
      });

      test('clears medical services', () {
        final original = DoctorFormState(
          medicalServices: <MedicalServiceModel>[],
        );

        final updated = original.copyWith(
          clearMedicalServices: true,
        );

        expect(updated.medicalServices, isEmpty);
      });

      test('clears selected medical service IDs', () {
        final original = DoctorFormState(
          selectedMedicalServiceIds: ['service-1'],
        );

        final updated = original.copyWith(
          clearSelectedMedicalServiceIds: true,
        );

        expect(updated.selectedMedicalServiceIds, isEmpty);
      });

      test('clear flags take precedence over provided values', () {
        final original = DoctorFormState(
          doctor: createDoctor(),
          selectedSpecialtyId: 'specialty-1',
          selectedImageFile: File('test/assets/doctor.png'),
          imageExtension: 'png',
          errorMessage: 'Old error',
          selectedMedicalServiceIds: ['service-1'],
        );

        final updated = original.copyWith(
          doctor: createDoctor(id: 'doctor-2'),
          selectedSpecialtyId: 'specialty-2',
          selectedImageFile: File('test/assets/new.png'),
          imageExtension: 'jpg',
          errorMessage: 'New error',
          medicalServices: <MedicalServiceModel>[],
          selectedMedicalServiceIds: ['service-2'],
          clearDoctor: true,
          clearSelectedSpecialtyId: true,
          clearSelectedImageFile: true,
          clearImageExtension: true,
          clearErrorMessage: true,
          clearMedicalServices: true,
          clearSelectedMedicalServiceIds: true,
        );

        expect(updated.doctor, isNull);
        expect(updated.selectedSpecialtyId, isNull);
        expect(updated.selectedImageFile, isNull);
        expect(updated.imageExtension, isNull);
        expect(updated.errorMessage, isNull);
        expect(updated.medicalServices, isEmpty);
        expect(updated.selectedMedicalServiceIds, isEmpty);
      });

      test('does not modify the original state', () {
        final original = DoctorFormState(
          status: DoctorFormStatus.ready,
          doctor: createDoctor(),
          selectedSpecialtyId: 'specialty-1',
          selectedImageFile: File('test/assets/doctor.png'),
          imageExtension: 'png',
          errorMessage: 'Test error',
          selectedMedicalServiceIds: ['service-1'],
        );

        final updated = original.copyWith(
          status: DoctorFormStatus.success,
          clearDoctor: true,
          clearSelectedSpecialtyId: true,
          clearSelectedImageFile: true,
          clearImageExtension: true,
          clearErrorMessage: true,
          clearSelectedMedicalServiceIds: true,
        );

        expect(original.status, DoctorFormStatus.ready);
        expect(original.doctor, isNotNull);
        expect(original.selectedSpecialtyId, 'specialty-1');
        expect(original.selectedImageFile, isNotNull);
        expect(original.imageExtension, 'png');
        expect(original.errorMessage, 'Test error');
        expect(original.selectedMedicalServiceIds, ['service-1']);

        expect(updated.status, DoctorFormStatus.success);
        expect(updated.doctor, isNull);
        expect(updated.selectedSpecialtyId, isNull);
        expect(updated.selectedImageFile, isNull);
        expect(updated.imageExtension, isNull);
        expect(updated.errorMessage, isNull);
        expect(updated.selectedMedicalServiceIds, isEmpty);
      });
    });

    group('Equatable', () {
      test('states with the same values are equal', () {
        final doctor = createDoctor();
        final imageFile = File('test/assets/doctor.png');

        final first = DoctorFormState(
          status: DoctorFormStatus.ready,
          doctor: doctor,
          selectedImageFile: imageFile,
          imageExtension: 'png',
          selectedMedicalServiceIds: ['service-1'],
        );

        final second = DoctorFormState(
          status: DoctorFormStatus.ready,
          doctor: doctor,
          selectedImageFile: imageFile,
          imageExtension: 'png',
          selectedMedicalServiceIds: ['service-1'],
        );

        expect(first, second);
        expect(first.hashCode, second.hashCode);
      });

      test('states with different values are not equal', () {
        const first = DoctorFormState(
          status: DoctorFormStatus.initial,
        );

        const second = DoctorFormState(
          status: DoctorFormStatus.loading,
        );

        expect(first, isNot(second));
      });

      test('props contains all state fields', () {
        const state = DoctorFormState();

        expect(state.props, [
          DoctorFormStatus.initial,
          null,
          const <SpecialtyModel>[],
          null,
          null,
          null,
          true,
          null,
          const <MedicalServiceModel>[],
          const <String>[],
          false,
        ]);
      });
    });
  });
}
