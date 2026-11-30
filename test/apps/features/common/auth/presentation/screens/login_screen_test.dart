import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_elevated_button.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit_state.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/screens/login_screen.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/screens/signup_screen.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/clickable_text_row.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_state.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthCubit extends MockCubit<AuthCubitState> implements AuthCubit {}

void main() {
  late MockAuthCubit cubit;
  late GoRouter router;

  setUp(() {
    cubit = MockAuthCubit();

    whenListen(
      cubit,
      const Stream<AuthCubitState>.empty(),
      initialState: const AuthCubitState(),
    );
  });

  tearDown(() {
    router.dispose();
  });

  Widget createTestApp({UserRole role = UserRole.patient}) {
    router = GoRouter(
      initialLocation: '/login?role=${role.name}',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) {
            final selectedRole =
                state.uri.queryParameters['role'] == UserRole.admin.name
                ? UserRole.admin
                : UserRole.patient;

            return LoginScreen(role: selectedRole);
          },
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: Text('Home Route')),
        ),
        GoRoute(
          path: '/admin/settings',
          builder: (context, state) =>
              const Scaffold(body: Text('Admin Settings Route')),
        ),
      ],
    );

    return BlocProvider<AuthCubit>.value(
      value: cubit,
      child: TranslationProvider(
        child: MaterialApp.router(routerConfig: router),
      ),
    );
  }

  group('LoginScreen', () {
    testWidgets('displays the login screen elements', (tester) async {
      await tester.pumpWidget(createTestApp());

      final t = Translations.of(tester.element(find.byType(LoginScreen)));

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(CustomElevatedButton), findsOneWidget);
      expect(find.byType(ClickableTextRow), findsOneWidget);

      expect(find.text(t.welcome), findsOneWidget);
      expect(find.text(t.email), findsOneWidget);
      expect(find.text(t.password), findsOneWidget);
      expect(find.text(t.logIn), findsWidgets);
      expect(find.text(t.forgotPassword), findsOneWidget);
    });

    testWidgets('displays the email and password fields', (tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.byKey(const ValueKey('login_email_field')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('login_password_field')),
        findsOneWidget,
      );
    });

    testWidgets('displays ClickableTextRow for patient role', (tester) async {
      await tester.pumpWidget(createTestApp(role: UserRole.patient));

      expect(find.byType(ClickableTextRow), findsOneWidget);
    });

    testWidgets('hides ClickableTextRow for admin role', (tester) async {
      await tester.pumpWidget(createTestApp(role: UserRole.admin));

      expect(find.byType(ClickableTextRow), findsNothing);
    });

    testWidgets('navigates to signup when the clickable text is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());

      final t = Translations.of(tester.element(find.byType(LoginScreen)));

      await tester.tap(find.text(t.join));
      await tester.pumpAndSettle();

      expect(find.byType(SignupScreen), findsOneWidget);
    });

    testWidgets('does not call login when the form is empty', (tester) async {
      await tester.pumpWidget(createTestApp());

      await tester.ensureVisible(find.byType(CustomElevatedButton));

      await tester.tap(find.byType(CustomElevatedButton));
      await tester.pumpAndSettle();

      verifyNever(
        () => cubit.login(email: '', password: '', role: UserRole.patient),
      );
    });

    testWidgets('calls login with the correct credentials', (tester) async {
      when(
        () => cubit.login(
          email: 'patient@test.com',
          password: 'Password123!',
          role: UserRole.patient,
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createTestApp());

      await tester.enterText(
        find.byKey(const ValueKey('login_email_field')),
        'patient@test.com',
      );

      await tester.enterText(
        find.byKey(const ValueKey('login_password_field')),
        'Password123!',
      );

      await tester.ensureVisible(find.byType(CustomElevatedButton));

      await tester.tap(find.byType(CustomElevatedButton));
      await tester.pump();

      verify(
        () => cubit.login(
          email: 'patient@test.com',
          password: 'Password123!',
          role: UserRole.patient,
        ),
      ).called(1);
    });
  });
}
