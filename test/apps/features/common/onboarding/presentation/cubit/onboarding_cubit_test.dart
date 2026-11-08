import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:doctor_hunt/apps/features/common/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:doctor_hunt/apps/features/common/onboarding/presentation/cubit/onboarding_state.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('OnboardingCubit', () {
    test('should have OnboardingInitial as initial state', () {
      final cubit = OnboardingCubit(prefs);

      expect(cubit.state, isA<OnboardingInitial>());

      cubit.close();
    });

    group('hasSeenOnboarding', () {
      test('should return false when onboarding status is not saved', () {
        final cubit = OnboardingCubit(prefs);

        expect(cubit.hasSeenOnboarding, isFalse);

        cubit.close();
      });

      test('should return true when onboarding status is saved', () async {
        await prefs.setBool('hasSeenOnboarding', true);

        final cubit = OnboardingCubit(prefs);

        expect(cubit.hasSeenOnboarding, isTrue);

        cubit.close();
      });
    });

    group('checkOnboardingStatus', () {
      blocTest<OnboardingCubit, OnboardingState>(
        'should emit [OnboardingLoading, OnboardingNotCompleted] '
        'when onboarding has not been completed',
        build: () => OnboardingCubit(prefs),
        act: (cubit) => cubit.checkOnboardingStatus(),
        expect: () => [isA<OnboardingLoading>(), isA<OnboardingNotCompleted>()],
      );

      blocTest<OnboardingCubit, OnboardingState>(
        'should emit [OnboardingLoading, OnboardingCompleted] '
        'when onboarding has been completed',
        setUp: () async {
          await prefs.setBool('hasSeenOnboarding', true);
        },
        build: () => OnboardingCubit(prefs),
        act: (cubit) => cubit.checkOnboardingStatus(),
        expect: () => [isA<OnboardingLoading>(), isA<OnboardingCompleted>()],
      );
    });

    group('completeOnboarding', () {
      blocTest<OnboardingCubit, OnboardingState>(
        'should save onboarding status and emit OnboardingCompleted',
        build: () => OnboardingCubit(prefs),
        act: (cubit) => cubit.completeOnboarding(),
        expect: () => [isA<OnboardingCompleted>()],
        verify: (cubit) {
          expect(cubit.hasSeenOnboarding, isTrue);
        },
      );
    });
  });
}
