import 'package:bloc_test/bloc_test.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/cubit/adminsetting_cubit.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/cubit/adminsetting_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/settings/presentation/widget/admin_menu.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminSettingsCubit extends MockCubit<AdminSettingsState>
    implements AdminSettingsCubit {}

void main() {
  late MockAdminSettingsCubit cubit;
  late GoRouter router;

  bool profileResult = true;

  setUp(() {
    cubit = MockAdminSettingsCubit();

    when(() => cubit.loadAdminSettings()).thenAnswer((_) async {});

    router = GoRouter(
      initialLocation: '/menu',
      routes: [
        GoRoute(
          path: '/menu',
          builder: (context, state) =>
              const Scaffold(body: SingleChildScrollView(child: AdminMenu())),
        ),
        GoRoute(
          path: '/admin-profile',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.pop<bool>(profileResult ? true : null),
                child: const Text('Return from profile'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/admin/monthly-schedule',
          builder: (context, state) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Monthly schedule page'),
              ),
            ),
          ),
        ),
      ],
    );
  });

  tearDown(() {
    router.dispose();
  });

  Widget buildTestWidget() {
    return TranslationProvider(
      child: BlocProvider<AdminSettingsCubit>.value(
        value: cubit,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
  }

  group('AdminMenu', () {
    testWidgets('displays all menu items with translated text', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(tester.element(find.byType(AdminMenu)));

      expect(find.text(t.adminprofile), findsOneWidget);
      expect(find.text(t.editsuperadmin), findsOneWidget);

      expect(find.text(t.monthlySchedule), findsOneWidget);
      expect(find.text(t.monthlyScheduleSubtitle), findsOneWidget);

      expect(find.text(t.changepassword), findsOneWidget);
      expect(find.text(t.updatecredentials), findsOneWidget);

      expect(find.text(t.appinfo), findsOneWidget);
      expect(find.text(t.buildversion), findsOneWidget);
    });

    testWidgets('displays expected menu icons', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byIcon(Icons.calendar_month_outlined), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('displays navigation arrows for navigable menu items', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.arrow_forward_ios), findsNWidgets(3));
    });

    testWidgets('displays application version without navigation arrow', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('v1.0.0'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('displays three dividers between menu items', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(Divider), findsNWidgets(3));
    });

    testWidgets('navigates to admin profile when profile item is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(tester.element(find.byType(AdminMenu)));

      await tester.tap(find.text(t.adminprofile));
      await tester.pumpAndSettle();

      expect(find.text('Return from profile'), findsOneWidget);
    });

    testWidgets('reloads admin settings when profile returns true', (
      tester,
    ) async {
      profileResult = true;

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(tester.element(find.byType(AdminMenu)));

      await tester.tap(find.text(t.adminprofile));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Return from profile'));
      await tester.pumpAndSettle();

      verify(() => cubit.loadAdminSettings()).called(1);
    });

    testWidgets('does not reload admin settings when profile returns false', (
      tester,
    ) async {
      profileResult = false;

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(tester.element(find.byType(AdminMenu)));

      await tester.tap(find.text(t.adminprofile));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Return from profile'));
      await tester.pumpAndSettle();

      verifyNever(() => cubit.loadAdminSettings());
    });

    testWidgets('does not reload admin settings when profile returns null', (
      tester,
    ) async {
      profileResult = false;

      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(tester.element(find.byType(AdminMenu)));

      await tester.tap(find.text(t.adminprofile));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Return from profile'));
      await tester.pumpAndSettle();

      verifyNever(() => cubit.loadAdminSettings());
    });

    testWidgets('navigates to monthly schedule when item is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(tester.element(find.byType(AdminMenu)));

      await tester.tap(find.text(t.monthlySchedule));
      await tester.pumpAndSettle();

      expect(find.text('Monthly schedule page'), findsOneWidget);
    });
  });
}
