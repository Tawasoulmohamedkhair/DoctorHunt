import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/specialty_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctors_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DoctorModel createDoctor({
    String id = 'doctor-1',
    String fullName = 'Ahmed Mohamed',
    String specialtyId = 'specialty-1',
    String specialtyName = 'Cardiology',
    bool isActive = true,
  }) {
    return DoctorModel(
      id: id,
      fullName: fullName,
      specialtyId: specialtyId,
      specialtyName: specialtyName,
      rating: 4.5,
      reviewsCount: 20,
      fee: 15.0,
      isActive: isActive,
    );
  }

  group('AdminDoctorsState', () {
    group('constructor', () {
      test('uses the correct default values', () {
        const state = AdminDoctorsState();

        expect(state.status, AdminDoctorsStatus.initial);
        expect(state.doctors, isEmpty);
        expect(state.specialties, isEmpty);
        expect(state.selectedSpecialtyId, isNull);
        expect(state.searchQuery, isEmpty);
        expect(state.errorMessage, isNull);
        expect(state.operationErrorMessage, isNull);
      });
      test('accepts a list of specialties', () {
        const specialties = [
          SpecialtyModel(id: 'specialty-1', name: 'Cardiology'),
          SpecialtyModel(id: 'specialty-2', name: 'Dermatology'),
        ];

        final state = AdminDoctorsState(specialties: specialties);

        expect(state.specialties, specialties);
        expect(state.specialties.length, 2);
        expect(state.specialties.first.name, 'Cardiology');
      });

      test('accepts custom values', () {
        final doctor = createDoctor();

        final state = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor],
          selectedSpecialtyId: 'specialty-1',
          searchQuery: 'ahmed',
          errorMessage: 'Test error',
          operationErrorMessage: 'Operation error',
        );

        expect(state.status, AdminDoctorsStatus.success);
        expect(state.doctors, [doctor]);
        expect(state.selectedSpecialtyId, 'specialty-1');
        expect(state.searchQuery, 'ahmed');
        expect(state.errorMessage, 'Test error');
        expect(state.operationErrorMessage, 'Operation error');
      });
    });

    group('filteredDoctors', () {
      final doctors = [
        createDoctor(
          id: 'doctor-1',
          fullName: 'Ahmed Mohamed',
          specialtyId: 'specialty-1',
          specialtyName: 'Cardiology',
        ),
        createDoctor(
          id: 'doctor-2',
          fullName: 'Sara Ali',
          specialtyId: 'specialty-2',
          specialtyName: 'Dermatology',
        ),
        createDoctor(
          id: 'doctor-3',
          fullName: 'Mohamed Ahmed',
          specialtyId: 'specialty-1',
          specialtyName: 'Cardiology',
        ),
      ];

      test('returns all doctors when no filters are applied', () {
        final state = AdminDoctorsState(doctors: doctors);

        expect(state.filteredDoctors, doctors);
      });

      test('filters doctors by selected specialty', () {
        final state = AdminDoctorsState(
          doctors: doctors,
          selectedSpecialtyId: 'specialty-1',
        );

        expect(state.filteredDoctors.map((doctor) => doctor.id).toList(), [
          'doctor-1',
          'doctor-3',
        ]);
      });

      test('filters doctors by first name', () {
        final state = AdminDoctorsState(doctors: doctors, searchQuery: 'ahmed');

        expect(state.filteredDoctors.map((doctor) => doctor.id).toList(), [
          'doctor-1',
        ]);
      });

      test('filters doctors by specialty name', () {
        final state = AdminDoctorsState(doctors: doctors, searchQuery: 'derm');

        expect(state.filteredDoctors.map((doctor) => doctor.id).toList(), [
          'doctor-2',
        ]);
      });

      test('combines specialty and search filters', () {
        final state = AdminDoctorsState(
          doctors: doctors,
          selectedSpecialtyId: 'specialty-1',
          searchQuery: 'ahmed',
        );

        expect(state.filteredDoctors.map((doctor) => doctor.id).toList(), [
          'doctor-1',
        ]);
      });

      test('returns an empty list when no doctor matches the filters', () {
        final state = AdminDoctorsState(
          doctors: doctors,
          searchQuery: 'unknown',
        );

        expect(state.filteredDoctors, isEmpty);
      });

      test('matches the first name instead of the remaining full name', () {
        final state = AdminDoctorsState(
          doctors: doctors,
          searchQuery: 'mohamed',
        );

        expect(state.filteredDoctors.map((doctor) => doctor.id).toList(), [
          'doctor-3',
        ]);
      });

      test('does not modify the original doctors list', () {
        final state = AdminDoctorsState(doctors: doctors);

        state.filteredDoctors;

        expect(state.doctors, doctors);
        expect(state.doctors.length, 3);
      });
    });

    group('activeDoctorsCount', () {
      test('returns the number of active doctors', () {
        final state = AdminDoctorsState(
          doctors: [
            createDoctor(id: 'doctor-1', isActive: true),
            createDoctor(id: 'doctor-2', isActive: false),
            createDoctor(id: 'doctor-3', isActive: true),
          ],
        );

        expect(state.activeDoctorsCount, 2);
      });

      test('returns zero when there are no doctors', () {
        const state = AdminDoctorsState();

        expect(state.activeDoctorsCount, 0);
      });

      test('returns zero when all doctors are inactive', () {
        final state = AdminDoctorsState(
          doctors: [
            createDoctor(id: 'doctor-1', isActive: false),
            createDoctor(id: 'doctor-2', isActive: false),
          ],
        );

        expect(state.activeDoctorsCount, 0);
      });
    });

    group('copyWith', () {
      test('updates provided fields and preserves the others', () {
        final doctor = createDoctor();

        final original = AdminDoctorsState(
          status: AdminDoctorsStatus.loading,
          doctors: [doctor],
          selectedSpecialtyId: 'specialty-1',
          searchQuery: 'ahmed',
          errorMessage: 'Previous error',
          operationErrorMessage: 'Previous operation error',
        );

        final updated = original.copyWith(
          status: AdminDoctorsStatus.success,
          searchQuery: 'sara',
          errorMessage: 'New error',
        );

        expect(updated.status, AdminDoctorsStatus.success);
        expect(updated.doctors, [doctor]);
        expect(updated.selectedSpecialtyId, 'specialty-1');
        expect(updated.searchQuery, 'sara');
        expect(updated.errorMessage, 'New error');
        expect(updated.operationErrorMessage, 'Previous operation error');
      });

test('updates specialties and preserves other fields', () {
        const originalSpecialties = [
          SpecialtyModel(id: 'specialty-1', name: 'Cardiology'),
        ];

        const newSpecialties = [
          SpecialtyModel(id: 'specialty-2', name: 'Dermatology'),
          SpecialtyModel(id: 'specialty-3', name: 'Neurology'),
        ];

        final original = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          specialties: originalSpecialties,
          searchQuery: 'ahmed',
        );

        final updated = original.copyWith(specialties: newSpecialties);

        expect(updated.specialties, newSpecialties);
        expect(updated.status, original.status);
        expect(updated.searchQuery, original.searchQuery);
      });

      test('preserves specialties when not provided to copyWith', () {
        const specialties = [
          SpecialtyModel(id: 'specialty-1', name: 'Cardiology'),
        ];

        final original = AdminDoctorsState(specialties: specialties);

        final updated = original.copyWith(status: AdminDoctorsStatus.loading);

        expect(updated.specialties, specialties);
      });

      test('does not modify the original specialties list', () {
        const originalSpecialties = [
          SpecialtyModel(id: 'specialty-1', name: 'Cardiology'),
        ];

        const newSpecialties = [
          SpecialtyModel(id: 'specialty-2', name: 'Dermatology'),
        ];

        final original = AdminDoctorsState(specialties: originalSpecialties);

        final updated = original.copyWith(specialties: newSpecialties);

        expect(original.specialties, originalSpecialties);
        expect(updated.specialties, newSpecialties);
      });
      test('updates doctors and specialties', () {
        final doctor = createDoctor();

        final updated = const AdminDoctorsState().copyWith(doctors: [doctor]);

        expect(updated.doctors, [doctor]);
        expect(updated.specialties, isEmpty);
      });

      test('clears selected specialty when clearSelectedSpecialty is true', () {
        final original = AdminDoctorsState(selectedSpecialtyId: 'specialty-1');

        final updated = original.copyWith(clearSelectedSpecialty: true);

        expect(updated.selectedSpecialtyId, isNull);
      });

      test('clears search query when clearSearchQuery is true', () {
        final original = AdminDoctorsState(searchQuery: 'ahmed');

        final updated = original.copyWith(clearSearchQuery: true);

        expect(updated.searchQuery, isEmpty);
      });

      test('clears error message when clearErrorMessage is true', () {
        final original = AdminDoctorsState(errorMessage: 'Test error');

        final updated = original.copyWith(clearErrorMessage: true);

        expect(updated.errorMessage, isNull);
      });

      test('clears operation error when clearOperationError is true', () {
        final original = AdminDoctorsState(
          operationErrorMessage: 'Operation error',
        );

        final updated = original.copyWith(clearOperationError: true);

        expect(updated.operationErrorMessage, isNull);
      });

      test('clear flags take precedence over provided values', () {
        final original = AdminDoctorsState(
          selectedSpecialtyId: 'specialty-1',
          searchQuery: 'ahmed',
          errorMessage: 'Old error',
          operationErrorMessage: 'Old operation error',
        );

        final updated = original.copyWith(
          selectedSpecialtyId: 'specialty-2',
          searchQuery: 'sara',
          errorMessage: 'New error',
          operationErrorMessage: 'New operation error',
          clearSelectedSpecialty: true,
          clearSearchQuery: true,
          clearErrorMessage: true,
          clearOperationError: true,
        );

        expect(updated.selectedSpecialtyId, isNull);
        expect(updated.searchQuery, isEmpty);
        expect(updated.errorMessage, isNull);
        expect(updated.operationErrorMessage, isNull);
      });

      test('does not modify the original state', () {
        final original = AdminDoctorsState(
          status: AdminDoctorsStatus.initial,
          searchQuery: 'ahmed',
          errorMessage: 'Test error',
        );

        final updated = original.copyWith(
          status: AdminDoctorsStatus.success,
          clearSearchQuery: true,
          clearErrorMessage: true,
        );

        expect(original.status, AdminDoctorsStatus.initial);
        expect(original.searchQuery, 'ahmed');
        expect(original.errorMessage, 'Test error');

        expect(updated.status, AdminDoctorsStatus.success);
        expect(updated.searchQuery, isEmpty);
        expect(updated.errorMessage, isNull);
      });
    });

    group('Equatable', () {
      test('states with the same values are equal', () {
        final doctor = createDoctor();

        final first = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor],
          searchQuery: 'ahmed',
        );

        final second = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor],
          searchQuery: 'ahmed',
        );

        expect(first, second);
        expect(first.hashCode, second.hashCode);
      });

      test('states with different values are not equal', () {
        const first = AdminDoctorsState(status: AdminDoctorsStatus.initial);

        const second = AdminDoctorsState(status: AdminDoctorsStatus.loading);

        expect(first, isNot(second));
      });

      test('props contains all state fields', () {
        const state = AdminDoctorsState();

        expect(state.props, [
          AdminDoctorsStatus.initial,
          const <DoctorModel>[],
          const [],
          null,
          '',
          null,
          null,
        ]);
      });
    });
  });

group('SpecialtyModel', () {
    test('creates model with correct values', () {
      const specialty = SpecialtyModel(id: 'specialty-1', name: 'Cardiology');

      expect(specialty.id, 'specialty-1');
      expect(specialty.name, 'Cardiology');
    });

    test('creates model from map', () {
      final specialty = SpecialtyModel.fromMap({
        'id': 'specialty-1',
        'name': 'Cardiology',
      });

      expect(specialty.id, 'specialty-1');
      expect(specialty.name, 'Cardiology');
    });

    test('models with the same values are equal', () {
      const first = SpecialtyModel(id: 'specialty-1', name: 'Cardiology');

      const second = SpecialtyModel(id: 'specialty-1', name: 'Cardiology');

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('models with different values are not equal', () {
      const first = SpecialtyModel(id: 'specialty-1', name: 'Cardiology');

      const second = SpecialtyModel(id: 'specialty-2', name: 'Dermatology');

      expect(first, isNot(second));
    });

    test('props contains all model fields', () {
      const specialty = SpecialtyModel(id: 'specialty-1', name: 'Cardiology');

      expect(specialty.props, ['specialty-1', 'Cardiology']);
    });
  });
}
