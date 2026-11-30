
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_status_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    required bool isActive,
    required ValueChanged<bool> onChanged,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Scaffold(
          body: DoctorStatusCard(
            isActive: isActive,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  group('DoctorStatusCard', () {
    testWidgets('displays doctor status title', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: true,
          onChanged: (_) {},
        ),
      );

      final context = tester.element(find.byType(DoctorStatusCard));
      final t = Translations.of(context);

      expect(find.text(t.doctorStatus), findsOneWidget);
    });

    testWidgets('displays active status when doctor is active', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: true,
          onChanged: (_) {},
        ),
      );

      final context = tester.element(find.byType(DoctorStatusCard));
      final t = Translations.of(context);

      expect(find.text(t.activeAndAvailable), findsOneWidget);
      expect(find.text(t.inactive), findsNothing);
    });

    testWidgets('displays inactive status when doctor is inactive', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: false,
          onChanged: (_) {},
        ),
      );

      final context = tester.element(find.byType(DoctorStatusCard));
      final t = Translations.of(context);

      expect(find.text(t.inactive), findsOneWidget);
      expect(find.text(t.activeAndAvailable), findsNothing);
    });

    testWidgets('switch reflects active state', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: true,
          onChanged: (_) {},
        ),
      );

      final switchWidget = tester.widget<Switch>(
        find.byType(Switch),
      );

      expect(switchWidget.value, isTrue);
    });

    testWidgets('switch reflects inactive state', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: false,
          onChanged: (_) {},
        ),
      );

      final switchWidget = tester.widget<Switch>(
        find.byType(Switch),
      );

      expect(switchWidget.value, isFalse);
    });

    testWidgets('calls onChanged with false when active switch is tapped', (
      tester,
    ) async {
      bool? changedValue;

      await tester.pumpWidget(
        buildTestWidget(
          isActive: true,
          onChanged: (value) => changedValue = value,
        ),
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(changedValue, isFalse);
    });

    testWidgets('calls onChanged with true when inactive switch is tapped', (
      tester,
    ) async {
      bool? changedValue;

      await tester.pumpWidget(
        buildTestWidget(
          isActive: false,
          onChanged: (value) => changedValue = value,
        ),
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(changedValue, isTrue);
    });

    testWidgets('displays medical services icon', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: true,
          onChanged: (_) {},
        ),
      );

      expect(
        find.byIcon(Icons.medical_services_outlined),
        findsOneWidget,
      );
    });

    testWidgets('uses expected active track color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: true,
          onChanged: (_) {},
        ),
      );

      final switchWidget = tester.widget<Switch>(
        find.byType(Switch),
      );

      expect(switchWidget.activeTrackColor, AppColors.success);
      expect(switchWidget.activeThumbColor, AppColors.white);
    });

    testWidgets('renders inside a container', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          isActive: true,
          onChanged: (_) {},
        ),
      );

      expect(
        find.descendant(
          of: find.byType(DoctorStatusCard),
          matching: find.byType(Container),
        ),
        findsWidgets,
      );
    });
  });
}
