import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/features/admin/core/model/specialty_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctors_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/cubit/admindoctors_state.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDoctorRepository extends Mock implements DoctorRepository {}

void main() {
  late MockDoctorRepository repository;

  const doctor1 = DoctorModel(
    id: 'doctor-1',
    fullName: 'Mohamed Ahmed',
    specialtyId: 'specialty-1',
    specialtyName: 'Cardiology',
    imageUrl: null,
    rating: 4.5,
    reviewsCount: 10,
    fee: 25,
    isActive: true,
  );

  const doctor2 = DoctorModel(
    id: 'doctor-2',
    fullName: 'Sara Ali',
    specialtyId: 'specialty-2',
    specialtyName: 'Dermatology',
    imageUrl: null,
    rating: 3.0,
    reviewsCount: 5,
    fee: 20,
    isActive: false,
  );

  const specialty1 = SpecialtyModel(id: 'specialty-1', name: 'Cardiology');

  const specialty2 = SpecialtyModel(id: 'specialty-2', name: 'Dermatology');

  setUp(() {
    repository = MockDoctorRepository();
  });

  group('AdminDoctorsCubit', () {
    group('loadDoctors', () {
      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'emits loading then success when doctors and specialties load successfully',
        build: () {
          when(
            () => repository.getDoctors(),
          ).thenAnswer((_) async => [doctor1, doctor2]);

          when(
            () => repository.getSpecialties(),
          ).thenAnswer((_) async => [specialty1, specialty2]);

          return AdminDoctorsCubit(repository);
        },
        act: (cubit) => cubit.loadDoctors(),
        expect: () => [
          const AdminDoctorsState(status: AdminDoctorsStatus.loading),
          const AdminDoctorsState(
            status: AdminDoctorsStatus.success,
            doctors: [doctor1, doctor2],
            specialties: [specialty1, specialty2],
          ),
        ],
        verify: (_) {
          verify(() => repository.getDoctors()).called(1);
          verify(() => repository.getSpecialties()).called(1);
        },
      );

      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'emits failure when loading doctors fails',
        build: () {
          when(
            () => repository.getDoctors(),
          ).thenThrow(Exception('Database error'));

          when(
            () => repository.getSpecialties(),
          ).thenAnswer((_) async => [specialty1, specialty2]);

          return AdminDoctorsCubit(repository);
        },
        act: (cubit) => cubit.loadDoctors(),
        expect: () => [
          const AdminDoctorsState(status: AdminDoctorsStatus.loading),
          isA<AdminDoctorsState>()
              .having(
                (state) => state.status,
                'status',
                AdminDoctorsStatus.failure,
              )
              .having(
                (state) => state.errorMessage,
                'errorMessage',
                t.unabletoloaddoctors,
              ),
        ],
      );

      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'keeps existing doctors when refreshing fails',
        build: () {
          when(
            () => repository.getDoctors(),
          ).thenThrow(Exception('Database error'));

          when(
            () => repository.getSpecialties(),
          ).thenAnswer((_) async => [specialty1, specialty2]);

          return AdminDoctorsCubit(repository);
        },
        seed: () => const AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          specialties: [specialty1, specialty2],
        ),
        act: (cubit) => cubit.loadDoctors(isRefresh: true),
        expect: () => [
          const AdminDoctorsState(
            status: AdminDoctorsStatus.refreshing,
            doctors: [doctor1, doctor2],
            specialties: [specialty1, specialty2],
          ),
          isA<AdminDoctorsState>()
              .having(
                (state) => state.status,
                'status',
                AdminDoctorsStatus.success,
              )
              .having((state) => state.doctors, 'doctors', [doctor1, doctor2])
              .having(
                (state) => state.operationErrorMessage,
                'operationErrorMessage',
                t.unabletoloaddoctors,
              ),
        ],
      );
    });

    group('searchDoctors', () {
      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'updates the search query after the debounce duration',
        build: () {
          return AdminDoctorsCubit(repository);
        },
        act: (cubit) async {
          cubit.searchDoctors('Mohamed');
          await Future<void>.delayed(const Duration(milliseconds: 600));
        },
        expect: () => [const AdminDoctorsState(searchQuery: 'mohamed')],
      );

      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'uses only the latest query when searches happen rapidly',
        build: () {
          return AdminDoctorsCubit(repository);
        },
        act: (cubit) async {
          cubit.searchDoctors('Mo');
          await Future<void>.delayed(const Duration(milliseconds: 100));

          cubit.searchDoctors('Mohamed');
          await Future<void>.delayed(const Duration(milliseconds: 600));
        },
        expect: () => [const AdminDoctorsState(searchQuery: 'mohamed')],
      );
    });

    group('selectSpecialty', () {
      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'selects a specialty',
        build: () => AdminDoctorsCubit(repository),
        act: (cubit) => cubit.selectSpecialty('specialty-1'),
        expect: () => [
          const AdminDoctorsState(selectedSpecialtyId: 'specialty-1'),
        ],
      );

      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'clears the selected specialty when null is selected',
        build: () => AdminDoctorsCubit(repository),
        seed: () => const AdminDoctorsState(selectedSpecialtyId: 'specialty-1'),
        act: (cubit) => cubit.selectSpecialty(null),
        expect: () => [const AdminDoctorsState()],
      );
    });

    group('toggleDoctorStatus', () {
      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'updates doctor status successfully',
        build: () {
          when(
            () => repository.updateDoctorStatus(
              doctorId: 'doctor-1',
              isActive: false,
            ),
          ).thenAnswer((_) async {});

          return AdminDoctorsCubit(repository);
        },
        seed: () => const AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          specialties: [specialty1, specialty2],
        ),
        act: (cubit) =>
            cubit.toggleDoctorStatus(doctorId: 'doctor-1', isActive: false),
        expect: () => [
          const AdminDoctorsState(
            status: AdminDoctorsStatus.success,
            doctors: [
              DoctorModel(
                id: 'doctor-1',
                fullName: 'Mohamed Ahmed',
                specialtyId: 'specialty-1',
                specialtyName: 'Cardiology',
                imageUrl: null,
                rating: 4.5,
                reviewsCount: 10,
                fee: 25,
                isActive: false,
              ),
              doctor2,
            ],
            specialties: [specialty1, specialty2],
          ),
        ],
        verify: (_) {
          verify(
            () => repository.updateDoctorStatus(
              doctorId: 'doctor-1',
              isActive: false,
            ),
          ).called(1);
        },
      );

      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'preserves doctors when updating status fails',
        build: () {
          when(
            () => repository.updateDoctorStatus(
              doctorId: 'doctor-1',
              isActive: false,
            ),
          ).thenThrow(Exception('Database error'));

          return AdminDoctorsCubit(repository);
        },
        seed: () => const AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          specialties: [specialty1, specialty2],
        ),
        act: (cubit) =>
            cubit.toggleDoctorStatus(doctorId: 'doctor-1', isActive: false),
        expect: () => [
          isA<AdminDoctorsState>()
              .having(
                (state) => state.status,
                'status',
                AdminDoctorsStatus.success,
              )
              .having((state) => state.doctors, 'doctors', [doctor1, doctor2])
              .having(
                (state) => state.operationErrorMessage,
                'operationErrorMessage',
                t.unableToUpdateDoctorStatus,
              ),
        ],
      );
    });

    group('deleteDoctor', () {
      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'removes doctor successfully',
        build: () {
          when(
            () => repository.deleteDoctor('doctor-1'),
          ).thenAnswer((_) async {});

          return AdminDoctorsCubit(repository);
        },
        seed: () => const AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          specialties: [specialty1, specialty2],
        ),
        act: (cubit) => cubit.deleteDoctor('doctor-1'),
        expect: () => [
          const AdminDoctorsState(
            status: AdminDoctorsStatus.success,
            doctors: [doctor2],
            specialties: [specialty1, specialty2],
          ),
        ],
        verify: (_) {
          verify(() => repository.deleteDoctor('doctor-1')).called(1);
        },
      );

      blocTest<AdminDoctorsCubit, AdminDoctorsState>(
        'preserves doctors when deletion fails',
        build: () {
          when(
            () => repository.deleteDoctor('doctor-1'),
          ).thenThrow(Exception('Database error'));

          return AdminDoctorsCubit(repository);
        },
        seed: () => const AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          specialties: [specialty1, specialty2],
        ),
        act: (cubit) => cubit.deleteDoctor('doctor-1'),
        expect: () => [
          isA<AdminDoctorsState>()
              .having(
                (state) => state.status,
                'status',
                AdminDoctorsStatus.success,
              )
              .having((state) => state.doctors, 'doctors', [doctor1, doctor2])
              .having(
                (state) => state.operationErrorMessage,
                'operationErrorMessage',
                t.unableToDeleteDoctorFromList,
              ),
        ],
      );
    });

    group('computed properties', () {
      test('filteredDoctors searches by doctor first name', () {
        const state = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          searchQuery: 'mohamed',
        );

        expect(state.filteredDoctors, [doctor1]);
      });

      test('filteredDoctors searches by specialty name', () {
        const state = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          searchQuery: 'dermatology',
        );

        expect(state.filteredDoctors, [doctor2]);
      });

      test('filteredDoctors filters by selected specialty', () {
        const state = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
          selectedSpecialtyId: 'specialty-1',
        );

        expect(state.filteredDoctors, [doctor1]);
      });

      test('activeDoctorsCount counts active doctors only', () {
        const state = AdminDoctorsState(
          status: AdminDoctorsStatus.success,
          doctors: [doctor1, doctor2],
        );

        expect(state.activeDoctorsCount, 1);
      });
    });
  });
}
