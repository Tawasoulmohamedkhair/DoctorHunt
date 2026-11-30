
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/navigation/widgets/admin_navigation_bar.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late GoRouter router;

  const doctorsPath = '/admin/doctors';
  const appointmentsPath = '/admin/appointments';
  const settingsPath = '/admin/settings';

  Widget buildTestWidget({String initialLocation = doctorsPath}) {
    router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: doctorsPath,
          builder: (context, state) => const _TestPage(),
        ),
        GoRoute(
          path: appointmentsPath,
          builder: (context, state) => const _TestPage(),
        ),
        GoRoute(
          path: settingsPath,
          builder: (context, state) => const _TestPage(),
        ),
      ],
    );

    return TranslationProvider(
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  Future<void> pumpNavigationBar(
    WidgetTester tester, {
    String initialLocation = doctorsPath,
  }) async {
    await tester.pumpWidget(
      buildTestWidget(initialLocation: initialLocation),
    );
    await tester.pumpAndSettle();
  }

  tearDown(() {
    router.dispose();
  });

  group('AdminNavigationBar', () {
    testWidgets('renders navigation bar', (tester) async {
      await pumpNavigationBar(tester);

      expect(find.byType(AdminNavigationBar), findsOneWidget);
    });

    testWidgets('displays all navigation items', (tester) async {
      await pumpNavigationBar(tester);

      final t = Translations.of(
        tester.element(find.byType(AdminNavigationBar)),
      );

      expect(find.text(t.doctors), findsOneWidget);
      expect(find.text(t.appointments), findsOneWidget);
      expect(find.text(t.settings), findsOneWidget);
    });

    testWidgets('displays the correct navigation icons', (tester) async {
      await pumpNavigationBar(tester);

      expect(
        find.byIcon(Icons.medical_services_outlined),
        findsOneWidget,
      );
      expect(
        find.byIcon(Icons.calendar_month_outlined),
        findsOneWidget,
      );
      expect(
        find.byIcon(Icons.settings_outlined),
        findsOneWidget,
      );
    });
testWidgets('uses white background', (tester) async {
  await pumpNavigationBar(tester);

  final container = tester.widget<Container>(
    find.descendant(
      of: find.byType(AdminNavigationBar),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == AppColors.white,
      ),
    ),
  );

  final decoration = container.decoration! as BoxDecoration;

  expect(decoration.color, AppColors.white);
});


    testWidgets('selects doctors item on doctors route', (tester) async {
      await pumpNavigationBar(tester);

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.medical_services_outlined),
      );

      expect(icon.color, AppColors.success);
    });

    testWidgets('selects appointments item on appointments route', (
      tester,
    ) async {
      await pumpNavigationBar(
        tester,
        initialLocation: appointmentsPath,
      );

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.calendar_month_outlined),
      );

      expect(icon.color, AppColors.success);
    });

    testWidgets('selects settings item on settings route', (tester) async {
      await pumpNavigationBar(
        tester,
        initialLocation: settingsPath,
      );

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.settings_outlined),
      );

      expect(icon.color, AppColors.success);
    });

    testWidgets('uses unselected color for inactive items', (tester) async {
      await pumpNavigationBar(tester);

      final appointmentsIcon = tester.widget<Icon>(
        find.byIcon(Icons.calendar_month_outlined),
      );

      final settingsIcon = tester.widget<Icon>(
        find.byIcon(Icons.settings_outlined),
      );

      expect(appointmentsIcon.color, AppColors.slateBlue);
      expect(settingsIcon.color, AppColors.slateBlue);
    });

    testWidgets('navigates to appointments when tapped', (tester) async {
      await pumpNavigationBar(tester);

      await tester.tap(
        find.byIcon(Icons.calendar_month_outlined),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, appointmentsPath);

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.calendar_month_outlined),
      );

      expect(icon.color, AppColors.success);
    });

    testWidgets('navigates to settings when tapped', (tester) async {
      await pumpNavigationBar(tester);

      await tester.tap(
        find.byIcon(Icons.settings_outlined),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, settingsPath);

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.settings_outlined),
      );

      expect(icon.color, AppColors.success);
    });

    testWidgets('navigates to doctors when tapped', (tester) async {
      await pumpNavigationBar(
        tester,
        initialLocation: settingsPath,
      );

      await tester.tap(
        find.byIcon(Icons.medical_services_outlined),
      );
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, doctorsPath);

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.medical_services_outlined),
      );

      expect(icon.color, AppColors.success);
    });
  });
}

class _TestPage extends StatelessWidget {
  const _TestPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Test Page'),
      ),
      bottomNavigationBar: AdminNavigationBar(),
    );
  }
}
