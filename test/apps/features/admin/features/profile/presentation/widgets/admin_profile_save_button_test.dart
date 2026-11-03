
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/widgets/admin_profile_save_button.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    required bool isSaving,
    String label = 'Save Changes',
    VoidCallback? onPressed,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AdminProfileSaveButton(
          isSaving: isSaving,
          label: label,
          onPressed: onPressed ?? () {},
        ),
      ),
    );
  }

  group('AdminProfileSaveButton', () {
    testWidgets('displays the provided label when not saving', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isSaving: false, label: 'Save Profile'),
      );

      expect(find.text('Save Profile'), findsOneWidget);
    });

    testWidgets('displays check icon when not saving', (tester) async {
      await tester.pumpWidget(buildTestWidget(isSaving: false));

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('does not display loading indicator when not saving', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(isSaving: false));

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('displays loading indicator when saving', (tester) async {
      await tester.pumpWidget(buildTestWidget(isSaving: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );

      expect(indicator.strokeWidth, 2);
    });

    testWidgets('uses 20x20 loading indicator dimensions', (tester) async {
      await tester.pumpWidget(buildTestWidget(isSaving: true));

      final sizedBox = tester.widget<SizedBox>(
        find.ancestor(
          of: find.byType(CircularProgressIndicator),
          matching: find.byType(SizedBox),
        ).first,
      );

      expect(sizedBox.width, 20);
      expect(sizedBox.height, 20);
    });

    testWidgets('does not display label or check icon when saving', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isSaving: true, label: 'Save Profile'),
      );

      expect(find.text('Save Profile'), findsNothing);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('invokes onPressed when button is tapped', (tester) async {
      var wasPressed = false;

      await tester.pumpWidget(
        buildTestWidget(
          isSaving: false,
          onPressed: () => wasPressed = true,
        ),
      );

      await tester.tap(find.byType(CustomElevatedButton));
      await tester.pump();

      expect(wasPressed, isTrue);
    });

    testWidgets('does not invoke onPressed when saving', (tester) async {
      var wasPressed = false;

      await tester.pumpWidget(
        buildTestWidget(
          isSaving: true,
          onPressed: () => wasPressed = true,
        ),
      );

      await tester.tap(
        find.byType(CustomElevatedButton),
        warnIfMissed: false,
      );
      await tester.pump();

      expect(wasPressed, isFalse);
    });
  });
}

