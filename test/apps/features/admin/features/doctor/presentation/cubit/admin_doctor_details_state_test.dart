import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctordetails_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DoctorModel createDoctor({
    String id = 'doctor-1',
    String fullName = 'Dr. Ahmed',
  }) {
    return DoctorModel(
      id: id,
      fullName: fullName,
      specialtyId: 'specialty-1',
      specialtyName: 'Cardiology',
      imageUrl: 'https://example.com/doctor.jpg',
      rating: 4.5,
      reviewsCount: 20,
      fee: 15.0,
      isActive: true,
    );
  }

  group('AdminDoctorDetailsState', () {
    group('constructor', () {
      test('uses the correct default values', () {
        const state = AdminDoctorDetailsState();

        expect(state.status, AdminDoctorDetailsStatus.initial);
        expect(state.doctor, isNull);
        expect(state.errorMessage, isNull);
      });

      test('accepts custom values', () {
        final doctor = createDoctor();

        final state = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.success,
          doctor: doctor,
          errorMessage: 'Test error',
        );

        expect(state.status, AdminDoctorDetailsStatus.success);
        expect(state.doctor, doctor);
        expect(state.errorMessage, 'Test error');
      });
    });

    group('copyWith', () {
      test('updates the provided fields and preserves the others', () {
        final doctor = createDoctor();

        final original = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.loading,
          doctor: doctor,
          errorMessage: 'Previous error',
        );

        final updated = original.copyWith(
          status: AdminDoctorDetailsStatus.success,
          errorMessage: 'New error',
        );

        expect(updated.status, AdminDoctorDetailsStatus.success);
        expect(updated.doctor, doctor);
        expect(updated.errorMessage, 'New error');
      });

      test('updates doctor while preserving other fields', () {
        final original = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.success,
          errorMessage: 'Test error',
        );

        final doctor = createDoctor();

        final updated = original.copyWith(doctor: doctor);

        expect(updated.doctor, doctor);
        expect(updated.status, original.status);
        expect(updated.errorMessage, original.errorMessage);
      });

      test('clears doctor when clearDoctor is true', () {
        final original = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.success,
          doctor: createDoctor(),
        );

        final updated = original.copyWith(clearDoctor: true);

        expect(updated.doctor, isNull);
      });

      test('clears error message when clearErrorMessage is true', () {
        final original = AdminDoctorDetailsState(errorMessage: 'Test error');

        final updated = original.copyWith(clearErrorMessage: true);

        expect(updated.errorMessage, isNull);
      });

      test('clearDoctor takes precedence over the provided doctor', () {
        final original = AdminDoctorDetailsState(doctor: createDoctor());

        final updated = original.copyWith(
          doctor: createDoctor(id: 'doctor-2'),
          clearDoctor: true,
        );

        expect(updated.doctor, isNull);
      });

      test('clearErrorMessage takes precedence over the provided message', () {
        final original = AdminDoctorDetailsState(
          errorMessage: 'Previous error',
        );

        final updated = original.copyWith(
          errorMessage: 'New error',
          clearErrorMessage: true,
        );

        expect(updated.errorMessage, isNull);
      });

      test('does not modify the original state', () {
        final original = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.initial,
          doctor: createDoctor(),
          errorMessage: 'Test error',
        );

        final updated = original.copyWith(
          status: AdminDoctorDetailsStatus.success,
          clearDoctor: true,
          clearErrorMessage: true,
        );

        expect(original.status, AdminDoctorDetailsStatus.initial);
        expect(original.doctor, isNotNull);
        expect(original.errorMessage, 'Test error');

        expect(updated.status, AdminDoctorDetailsStatus.success);
        expect(updated.doctor, isNull);
        expect(updated.errorMessage, isNull);
      });
    });

    group('Equatable', () {
      test('states with the same values are equal', () {
        final doctor = createDoctor();

        final first = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.success,
          doctor: doctor,
          errorMessage: 'Test error',
        );

        final second = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.success,
          doctor: doctor,
          errorMessage: 'Test error',
        );

        expect(first, second);
        expect(first.hashCode, second.hashCode);
      });

      test('states with different values are not equal', () {
        const first = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.initial,
        );

        const second = AdminDoctorDetailsState(
          status: AdminDoctorDetailsStatus.loading,
        );

        expect(first, isNot(second));
      });

      test('props contains all state fields', () {
        const state = AdminDoctorDetailsState();

        expect(state.props, [AdminDoctorDetailsStatus.initial, null, null]);
      });
    });
  });
}
