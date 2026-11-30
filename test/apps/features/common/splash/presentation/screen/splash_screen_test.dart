import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/features/common/auth/data/models/user_model.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit_state.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_state.dart';
import 'package:doctor_hunt/apps/features/common/splash/presentation/screen/splash_screen.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockAuthCubit extends MockCubit<AuthCubitState> implements AuthCubit {}

void main() {
  late MockAuthCubit authCubit;
  late GoRouter router;
  late SharedPreferences preferences;
  final authenticatedState = AuthCubitState(
    status: AuthStatus.success,
    isSessionChecked: true,
    user: UserModel(
      id: 'user-1',
      fullName: 'Ahmed Mohamed',
      email: 'ahmed@example.com',
      phone: '12345678',
      avatarUrl: null,
      role: UserRole.patient.name,
      isActive: true,
    ),
  );

  setUp(() async {
    await getIt.reset();

    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();

    getIt.registerSingleton<SharedPreferences>(preferences);

    authCubit = MockAuthCubit();


    whenListen(
     authCubit,
      const Stream<AuthCubitState>.empty(),
      initialState: const AuthCubitState(
        status: AuthStatus.unauthenticated,
        isSessionChecked: true,
      ),

    );

    router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) =>
              const Scaffold(body: Text('Onboarding Screen')),
        ),
        GoRoute(
          path: '/choose-role',
          builder: (context, state) =>
              const Scaffold(body: Text('Choose Role Screen')),
        ),
      ],
    );
  });

  tearDown(() {
    router.dispose();
  });

  Future<void> pumpSplashScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: TranslationProvider(
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );

    await tester.pump();
  }

  Future<void> finishSplashDelay(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  group('SplashScreen', () {
    testWidgets('should display app name', (tester) async {
      await pumpSplashScreen(tester);

      expect(find.text(t.appName), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    });

    testWidgets(
      'should navigate to onboarding when user has not seen onboarding',
      (tester) async {
        await pumpSplashScreen(tester);

        await finishSplashDelay(tester);

        expect(find.text('Onboarding Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'should navigate to choose role when onboarding was completed',
      (tester) async {
        await preferences.setBool('hasSeenOnboarding', true);

        await pumpSplashScreen(tester);

        await finishSplashDelay(tester);

        expect(find.text('Choose Role Screen'), findsOneWidget);
      },
    );

    testWidgets('should wait until session check is completed', (tester) async {
      const sessionCheckedState = AuthCubitState(
        status: AuthStatus.unauthenticated,
        isSessionChecked: true,
      );

      whenListen(
        authCubit,
        Stream<AuthCubitState>.fromIterable([sessionCheckedState]),
        initialState: const AuthCubitState(),
      );

      await pumpSplashScreen(tester);

      // Complete the 2-second delay.
      await tester.pump(const Duration(seconds: 2));

      // Allow the session state to be emitted and processed.
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Onboarding Screen'), findsOneWidget);
    });

    testWidgets('should not navigate when user is authenticated', (
      tester,
    ) async {
      whenListen(
        authCubit,
        const Stream<AuthCubitState>.empty(),
        initialState: authenticatedState,
      );

      await pumpSplashScreen(tester);

      await finishSplashDelay(tester);

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('Onboarding Screen'), findsNothing);
      expect(find.text('Choose Role Screen'), findsNothing);
    });
  });
}
