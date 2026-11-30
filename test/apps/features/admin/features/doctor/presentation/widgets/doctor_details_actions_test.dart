
import 'package:doctor_hunt/apps/core/widgets/custom_elevated_button.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_details_actions.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DoctorDetailsActions', () {
    late bool editCalled;
    late bool manageAvailabilityCalled;

    setUp(() {
      editCalled = false;
      manageAvailabilityCalled = false;
    });

    Widget buildTestWidget() {
      return MaterialApp(
        home: TranslationProvider(
          child: Builder(
            builder: (context) => Scaffold(
              body: DoctorDetailsActions(
                onEdit: () => editCalled = true,
                onManageAvailability: () =>
                    manageAvailabilityCalled = true,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('displays edit and manage availability buttons', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(CustomElevatedButton), findsOneWidget);
      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('displays translated button labels', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(
        find.byType(DoctorDetailsActions),
      );
      final t = Translations.of(context);

      expect(find.text(t.editDoctor), findsOneWidget);
      expect(find.text(t.manageAvailability), findsOneWidget);
    });

    testWidgets('calls onEdit when edit button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.tap(find.byType(CustomElevatedButton));
      await tester.pump();

      expect(editCalled, isTrue);
      expect(manageAvailabilityCalled, isFalse);
    });

    testWidgets(
      'calls onManageAvailability when outlined button is tapped',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());

        await tester.tap(find.byType(OutlinedButton));
        await tester.pump();

        expect(manageAvailabilityCalled, isTrue);
        expect(editCalled, isFalse);
      },
    );

    testWidgets('does not call callbacks before tapping', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(editCalled, isFalse);
      expect(manageAvailabilityCalled, isFalse);
    });

    testWidgets('renders both buttons inside a column', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final column = tester.widget<Column>(
        find.descendant(
          of: find.byType(DoctorDetailsActions),
          matching: find.byType(Column),
        ).first,
      );

      expect(column.children.length, 3);
      expect(column.children[0], isA<CustomElevatedButton>());
      expect(column.children[1], isA<SizedBox>());
      expect(column.children[2], isA<SizedBox>());
    });
  });
}
