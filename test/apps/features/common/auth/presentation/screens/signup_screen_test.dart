import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_elevated_button.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/cubit/auth_cubit_state.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/screens/login_screen.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/screens/signup_screen.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/clickable_text_row.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/privacy_agreement_widget.dart';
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

  Widget createTestApp() {
    router = GoRouter(
      initialLocation: '/signup',
      routes: [
        GoRoute(
          path: '/signup',
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) {
            final role =
                state.uri.queryParameters['role'] == UserRole.admin.name
                ? UserRole.admin
                : UserRole.patient;

            return LoginScreen(role: role);
          },
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: Text('Home Route')),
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

  group('SignupScreen', () {
    testWidgets('displays the signup screen elements', (tester) async {
      await tester.pumpWidget(createTestApp());

      final t = Translations.of(tester.element(find.byType(SignupScreen)));

      expect(find.byType(SignupScreen), findsOneWidget);
      expect(find.byType(CustomElevatedButton), findsOneWidget);
      expect(find.byType(ClickableTextRow), findsOneWidget);

      expect(find.text(t.signUpTitle), findsOneWidget);
      expect(find.text(t.name), findsOneWidget);
      expect(find.text(t.email), findsOneWidget);
      expect(find.text(t.password), findsOneWidget);
      expect(find.text(t.logIn), findsWidgets);
    });

    testWidgets('displays all three input fields', (tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.byType(TextFormField), findsNWidgets(3));
    });

    testWidgets('displays the privacy agreement widget', (tester) async {
      await tester.pumpWidget(createTestApp());

      expect(find.byType(PrivacyAgreementWidget), findsOneWidget);
    });

    testWidgets('navigates to login when the clickable text is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());

      final t = Translations.of(tester.element(find.byType(SignupScreen)));

      await tester.tap(find.text(t.logIn));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      final loginScreen = tester.widget<LoginScreen>(find.byType(LoginScreen));

      expect(loginScreen.role, UserRole.patient);
    });

    testWidgets('does not call signUp when the form is empty', (tester) async {
      await tester.pumpWidget(createTestApp());

      await tester.ensureVisible(find.byType(CustomElevatedButton));

      await tester.tap(find.byType(CustomElevatedButton));
      await tester.pumpAndSettle();

      verifyNever(() => cubit.signUp(email: '', password: '', fullName: ''));
    });

    testWidgets('does not call signUp without privacy agreement', (
      tester,
    ) async {
      await tester.pumpWidget(createTestApp());

      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'Ahmed Mohamed');

      await tester.enterText(fields.at(1), 'ahmed@test.com');

      await tester.enterText(fields.at(2), 'Password123!');

      await tester.ensureVisible(find.byType(CustomElevatedButton));

      await tester.tap(find.byType(CustomElevatedButton));
      await tester.pumpAndSettle();

      verifyNever(
        () => cubit.signUp(
          email: 'ahmed@test.com',
          password: 'Password123!',
          fullName: 'Ahmed Mohamed',
        ),
      );
    });
  });
}
