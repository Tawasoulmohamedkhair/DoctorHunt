import 'package:doctor_hunt/apps/features/common/onboarding/presentation/screen/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:doctor_hunt/apps/features/common/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';

void main() {
  late SharedPreferences prefs;
  late OnboardingCubit cubit;
  late GoRouter router;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    LocaleSettings.setLocaleSync(AppLocale.en);

    cubit = OnboardingCubit(prefs);

    router = GoRouter(
      initialLocation: '/onboarding',
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/choose-role',
          builder: (context, state) =>
              const Scaffold(body: Text('Choose Role Destination')),
        ),
      ],
    );
  });

  tearDown(() async {
    router.dispose();
    await cubit.close();
  });

 Future<void> pumpOnboardingScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<OnboardingCubit>.value(
        value: cubit,
        child: TranslationProvider(
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('OnboardingScreen', () {
    testWidgets('should display the first onboarding page', (tester) async {
      await pumpOnboardingScreen(tester);

      final t = Translations.of(tester.element(find.byType(OnboardingScreen)));

      expect(find.text(t.onboarding.pages[0].title), findsOneWidget);
      expect(find.text(t.onboarding.pages[0].description), findsOneWidget);
      expect(find.text(t.next), findsOneWidget);
      expect(find.text(t.skip), findsOneWidget);
    });

    testWidgets('should navigate to the next page when Next is pressed', (
      tester,
    ) async {
      await pumpOnboardingScreen(tester);

      final t = Translations.of(tester.element(find.byType(OnboardingScreen)));

      await tester.tap(find.text(t.next));
      await tester.pumpAndSettle();

      expect(find.text(t.onboarding.pages[1].title), findsOneWidget);
      expect(find.text(t.onboarding.pages[1].description), findsOneWidget);
    });

    testWidgets('should navigate through all onboarding pages', (tester) async {
      await pumpOnboardingScreen(tester);

      final t = Translations.of(tester.element(find.byType(OnboardingScreen)));

      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text(t.next));
        await tester.pumpAndSettle();

        expect(find.text(t.onboarding.pages[i + 1].title), findsOneWidget);
      }

      expect(find.text(t.getStarted), findsOneWidget);
    });

    testWidgets('should complete onboarding and navigate to ChooseRole '
        'when Get Started is pressed', (tester) async {
      await pumpOnboardingScreen(tester);

      final t = Translations.of(tester.element(find.byType(OnboardingScreen)));

      // Navigate to the last page.
      await tester.tap(find.text(t.next));
      await tester.pumpAndSettle();

      await tester.tap(find.text(t.next));
      await tester.pumpAndSettle();

      // Complete onboarding.
      await tester.tap(find.text(t.getStarted));
      await tester.pumpAndSettle();

      expect(find.text('Choose Role Destination'), findsOneWidget);
      expect(prefs.getBool('hasSeenOnboarding'), isTrue);
    });

    testWidgets('should skip onboarding and navigate to ChooseRole', (
      tester,
    ) async {
      await pumpOnboardingScreen(tester);

      final t = Translations.of(tester.element(find.byType(OnboardingScreen)));

      await tester.tap(find.text(t.skip));
      await tester.pumpAndSettle();

      expect(find.text('Choose Role Destination'), findsOneWidget);
      expect(prefs.getBool('hasSeenOnboarding'), isTrue);
    });

    testWidgets('should not overflow on a small screen', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpOnboardingScreen(tester);

      expect(tester.takeException(), isNull);
    });
  });
}
