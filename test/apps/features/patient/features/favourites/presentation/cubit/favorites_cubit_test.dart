import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/patient/features/favourites/data/repository/favorite_repository.dart';
import 'package:doctor_hunt/apps/features/patient/features/favourites/presentation/cubit/favorites_cubit.dart';
import 'package:doctor_hunt/apps/features/patient/features/favourites/presentation/cubit/favorites_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFavoriteRepository extends Mock implements FavoriteRepository {}

void main() {
  late MockFavoriteRepository repository;

  late Completer<Set<String>> completer;
  late Completer<Set<String>> firstCompleter;
  late Completer<Set<String>> secondCompleter;
  late Completer<void> completerVoid;

  const patientId = 'patient-1';
  const doctorId = 'doctor-1';
  const secondDoctorId = 'doctor-2';

  setUp(() {
    repository = MockFavoriteRepository();
  });

  group('FavoritesCubit', () {
    test('has an empty initial state', () async {
      final cubit = FavoritesCubit(repository);

      expect(cubit.state, equals(const FavoritesState()));

      await cubit.close();
    });

    group('loadFavorites', () {
      blocTest<FavoritesCubit, FavoritesState>(
        'emits loading and loaded states when loading succeeds',
        setUp: () {
          when(
            () => repository.getFavoriteDoctorIds(patientId),
          ).thenAnswer((_) async => {doctorId, secondDoctorId});
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) => cubit.loadFavorites(patientId),
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(doctorIds: {doctorId, secondDoctorId}),
        ],
        verify: (_) {
          verify(() => repository.getFavoriteDoctorIds(patientId)).called(1);
        },
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'emits an empty loaded state when no favorites exist',
        setUp: () {
          when(
            () => repository.getFavoriteDoctorIds(patientId),
          ).thenAnswer((_) async => <String>{});
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) => cubit.loadFavorites(patientId),
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(),
        ],
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'does not reload favorites for an already loaded patient',
        setUp: () {
          when(
            () => repository.getFavoriteDoctorIds(patientId),
          ).thenAnswer((_) async => {doctorId});
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) async {
          await cubit.loadFavorites(patientId);
          await cubit.loadFavorites(patientId);
        },
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(doctorIds: {doctorId}),
        ],
        verify: (_) {
          verify(() => repository.getFavoriteDoctorIds(patientId)).called(1);
        },
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'does not send duplicate requests while loading the same patient',
        setUp: () {
          completer = Completer<Set<String>>();

          when(
            () => repository.getFavoriteDoctorIds(patientId),
          ).thenAnswer((_) => completer.future);
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) async {
          final firstRequest = cubit.loadFavorites(patientId);
          final secondRequest = cubit.loadFavorites(patientId);

          completer.complete({doctorId});

          await Future.wait([firstRequest, secondRequest]);
        },
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(doctorIds: {doctorId}),
        ],
        verify: (_) {
          verify(() => repository.getFavoriteDoctorIds(patientId)).called(1);
        },
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'emits an error state when loading fails',
        setUp: () {
          when(
            () => repository.getFavoriteDoctorIds(patientId),
          ).thenThrow(Exception('Loading failed'));
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) => cubit.loadFavorites(patientId),
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(
            isLoading: false,
            errorCode: AppErrorCode.unexpected,
          ),
        ],
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'allows retrying after loading fails',
        setUp: () {
          var requestCount = 0;

          when(() => repository.getFavoriteDoctorIds(patientId)).thenAnswer((
            _,
          ) async {
            requestCount++;

            if (requestCount == 1) {
              throw Exception('Loading failed');
            }

            return {doctorId};
          });
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) async {
          await cubit.loadFavorites(patientId);
          await cubit.loadFavorites(patientId);
        },
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(
            isLoading: false,
            errorCode: AppErrorCode.unexpected,
          ),
          const FavoritesState(isLoading: true),
          const FavoritesState(doctorIds: {doctorId}),
        ],
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'ignores an old request when switching patients',
        setUp: () {
          firstCompleter = Completer<Set<String>>();
          secondCompleter = Completer<Set<String>>();

          when(
            () => repository.getFavoriteDoctorIds('patient-1'),
          ).thenAnswer((_) => firstCompleter.future);

          when(
            () => repository.getFavoriteDoctorIds('patient-2'),
          ).thenAnswer((_) => secondCompleter.future);
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) async {
          final firstRequest = cubit.loadFavorites('patient-1');
          final secondRequest = cubit.loadFavorites('patient-2');

          firstCompleter.complete({'old-doctor'});
          await firstRequest;

          secondCompleter.complete({'new-doctor'});
          await secondRequest;
        },
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(doctorIds: {'new-doctor'}),
        ],
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'ignores an old request after clearing favorites',
        setUp: () {
          completer = Completer<Set<String>>();

          when(
            () => repository.getFavoriteDoctorIds(patientId),
          ).thenAnswer((_) => completer.future);
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) async {
          final request = cubit.loadFavorites(patientId);

          cubit.clearFavorites();

          completer.complete({doctorId});
          await request;
        },
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(),
        ],
      );
    });

    group('clearFavorites', () {
      blocTest<FavoritesCubit, FavoritesState>(
        'clears all favorites and resets the state',
        setUp: () {
          when(
            () => repository.getFavoriteDoctorIds(patientId),
          ).thenAnswer((_) async => {doctorId, secondDoctorId});
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) async {
          await cubit.loadFavorites(patientId);
          cubit.clearFavorites();
        },
        expect: () => [
          const FavoritesState(isLoading: true),
          const FavoritesState(doctorIds: {doctorId, secondDoctorId}),
          const FavoritesState(),
        ],
      );
    });

    group('toggleFavorite', () {
      blocTest<FavoritesCubit, FavoritesState>(
        'adds a doctor to favorites successfully',
        setUp: () {
          when(
            () => repository.addFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          ).thenAnswer((_) async {});
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) =>
            cubit.toggleFavorite(patientId: patientId, doctorId: doctorId),
        expect: () => [
          const FavoritesState(doctorIds: {doctorId}),
        ],
        verify: (_) {
          verify(
            () => repository.addFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          ).called(1);

          verifyNever(
            () => repository.removeFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          );
        },
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'removes a doctor from favorites successfully',
        setUp: () {
          when(
            () => repository.removeFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          ).thenAnswer((_) async {});
        },
        build: () => FavoritesCubit(repository),
        seed: () => const FavoritesState(doctorIds: {doctorId}),
        act: (cubit) =>
            cubit.toggleFavorite(patientId: patientId, doctorId: doctorId),
        expect: () => [const FavoritesState()],
        verify: (_) {
          verify(
            () => repository.removeFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          ).called(1);

          verifyNever(
            () => repository.addFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          );
        },
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'restores the previous state when adding a favorite fails',
        setUp: () {
          when(
            () => repository.addFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          ).thenThrow(Exception('Adding favorite failed'));
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) =>
            cubit.toggleFavorite(patientId: patientId, doctorId: doctorId),
        expect: () => [
          const FavoritesState(doctorIds: {doctorId}),
          const FavoritesState(errorCode: AppErrorCode.unexpected),
        ],
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'restores the previous state when removing a favorite fails',
        setUp: () {
          when(
            () => repository.removeFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          ).thenThrow(Exception('Removing favorite failed'));
        },
        build: () => FavoritesCubit(repository),
        seed: () => const FavoritesState(doctorIds: {doctorId}),
        act: (cubit) =>
            cubit.toggleFavorite(patientId: patientId, doctorId: doctorId),
        expect: () => [
          const FavoritesState(),
          const FavoritesState(
            doctorIds: {doctorId},
            errorCode: AppErrorCode.unexpected,
          ),
        ],
      );

      blocTest<FavoritesCubit, FavoritesState>(
        'ignores a successful old operation after clearing favorites',
        setUp: () {
          completerVoid = Completer<void>();

          when(
            () => repository.addFavorite(
              patientId: patientId,
              doctorId: doctorId,
            ),
          ).thenAnswer((_) => completerVoid.future);
        },
        build: () => FavoritesCubit(repository),
        act: (cubit) async {
          final request = cubit.toggleFavorite(
            patientId: patientId,
            doctorId: doctorId,
          );

          cubit.clearFavorites();

          completerVoid.complete();
          await request;
        },
        expect: () => [
          const FavoritesState(doctorIds: {doctorId}),
          const FavoritesState(),
        ],
      );
    });
  });
}
