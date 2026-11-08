import 'package:doctor_hunt/apps/core/di/injection.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_cubit.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/cubit/role_selection_state.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/screen/chose_role_screen.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late GoRouter router;
  late RoleSelectionCubit cubit;

  setUp(() async {
    await getIt.reset();

    cubit = RoleSelectionCubit();

    getIt.registerFactory<RoleSelectionCubit>(() => cubit);
  });

  GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/choose-role',
      routes: [
        GoRoute(
          path: '/choose-role',
          builder: (context, state) => const ChooseRoleScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) {
            final role = state.uri.queryParameters['role'];

            return Scaffold(body: Text('Login role: $role'));
          },
        ),
      ],
    );
  }

  Future<void> pumpChooseRoleScreen(WidgetTester tester) async {
    router = createRouter();

    await tester.pumpWidget(
      TranslationProvider(child: MaterialApp.router(routerConfig: router)),
    );

    await tester.pumpAndSettle();
  }

  group('ChooseRoleScreen', () {
    testWidgets('should display the role selection content', (tester) async {
      await pumpChooseRoleScreen(tester);

      expect(find.text(t.appName), findsOneWidget);
      expect(find.text(t.chooseRole), findsOneWidget);
      expect(find.text(t.selectedRole), findsOneWidget);
      expect(find.text(t.patient), findsOneWidget);
      expect(find.text(t.admin), findsOneWidget);
      expect(find.text(t.kContinue), findsOneWidget);
    });

    testWidgets('should select patient by default', (tester) async {
      await pumpChooseRoleScreen(tester);

      final cubit = getIt<RoleSelectionCubit>();

      expect(cubit.state.selectedRole, UserRole.patient);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('should select admin when admin card is tapped', (
      tester,
    ) async {
      await pumpChooseRoleScreen(tester);

      await tester.tap(find.text(t.admin));
      await tester.pumpAndSettle();

      expect(cubit.state.selectedRole, UserRole.admin);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('should navigate to login with patient role by default', (
      tester,
    ) async {
      await pumpChooseRoleScreen(tester);

      await tester.tap(find.text(t.kContinue));
      await tester.pumpAndSettle();

      expect(find.text('Login role: patient'), findsOneWidget);
    });

    testWidgets('should navigate to login with admin role when selected', (
      tester,
    ) async {
      await pumpChooseRoleScreen(tester);

      await tester.tap(find.text(t.admin));
      await tester.pumpAndSettle();

      await tester.tap(find.text(t.kContinue));
      await tester.pumpAndSettle();

      expect(find.text('Login role: admin'), findsOneWidget);
    });
  });
}
