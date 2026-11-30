import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_app_text_field.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/reset_password_bottom_sheet.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({required ValueChanged<String> onPressed}) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showResetPasswordBottomSheet(context, onPressed: onPressed);
              },
              child: const Text('Open Bottom Sheet'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openBottomSheet(
    WidgetTester tester, {
    required ValueChanged<String> onPressed,
  }) async {
    await tester.pumpWidget(buildTestWidget(onPressed: onPressed));

    await tester.tap(find.text('Open Bottom Sheet'));
    await tester.pumpAndSettle();
  }

  group('ResetPasswordBottomSheet', () {
    testWidgets('displays title and description', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final context = tester.element(find.byType(ResetPasswordBottomSheet));

      expect(find.text(Translations.of(context).reset), findsNWidgets(2));
      expect(
        find.text(Translations.of(context).creatNewPassword),
        findsOneWidget,
      );
    });

    testWidgets('displays two password fields', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      expect(find.byType(CustomAppTextField), findsNWidgets(2));
    });

    testWidgets('uses password field type for both fields', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final fields = tester.widgetList<CustomAppTextField>(
        find.byType(CustomAppTextField),
      );

      expect(
        fields.every((field) => field.type == AppTextFieldType.password),
        isTrue,
      );
    });

    testWidgets('password fields are initially obscured', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final editableFields = tester.widgetList<EditableText>(
        find.byType(EditableText),
      );

      expect(editableFields.length, 2);
      expect(editableFields.every((field) => field.obscureText), isTrue);
    });

    
testWidgets('toggles password visibility', (tester) async {
  await openBottomSheet(
    tester,
    onPressed: (_) {},
  );

  final visibilityButtons = find.byIcon(Icons.visibility_off);

  expect(visibilityButtons, findsNWidgets(2));

  await tester.tap(visibilityButtons.first);
  await tester.pumpAndSettle();

  final editableFields = tester.widgetList<EditableText>(
    find.byType(EditableText),
  ).toList();

  expect(editableFields.first.obscureText, isFalse);
  expect(editableFields.last.obscureText, isTrue);

  expect(find.byIcon(Icons.visibility), findsOneWidget);
});


testWidgets('toggles confirm password visibility', (tester) async {
  await openBottomSheet(
    tester,
    onPressed: (_) {},
  );

  final visibilityButtons = find.byIcon(Icons.visibility_off);

  expect(visibilityButtons, findsNWidgets(2));

  await tester.tap(visibilityButtons.last);
  await tester.pumpAndSettle();

  final editableFields = tester.widgetList<EditableText>(
    find.byType(EditableText),
  ).toList();

  expect(editableFields.first.obscureText, isTrue);
  expect(editableFields.last.obscureText, isFalse);

  expect(find.byIcon(Icons.visibility), findsOneWidget);
});


    testWidgets('does not call onPressed when password is empty', (
      tester,
    ) async {
      var callbackCalled = false;

      await openBottomSheet(tester, onPressed: (_) => callbackCalled = true);

      final context = tester.element(find.byType(ResetPasswordBottomSheet));

      await tester.tap(find.text(Translations.of(context).reset).last);
      await tester.pumpAndSettle();

      expect(callbackCalled, isFalse);
    });

    testWidgets('does not call onPressed when confirm password is empty', (
      tester,
    ) async {
      var callbackCalled = false;

      await openBottomSheet(tester, onPressed: (_) => callbackCalled = true);

      final context = tester.element(find.byType(ResetPasswordBottomSheet));

      await tester.enterText(find.byType(EditableText).first, 'Password123');

      await tester.tap(find.text(Translations.of(context).reset).last);
      await tester.pumpAndSettle();

      expect(callbackCalled, isFalse);
    });

    testWidgets('shows error when passwords do not match', (tester) async {
      var callbackCalled = false;

      await openBottomSheet(tester, onPressed: (_) => callbackCalled = true);

      final context = tester.element(find.byType(ResetPasswordBottomSheet));

      await tester.enterText(find.byType(EditableText).first, 'Password123');

      await tester.enterText(find.byType(EditableText).last, 'Different123');

      await tester.tap(find.text(Translations.of(context).reset).last);
      await tester.pumpAndSettle();

      expect(
        find.text(Translations.of(context).passworddonotmatch),
        findsOneWidget,
      );
      expect(callbackCalled, isFalse);
    });

    testWidgets('calls onPressed with password when both passwords match', (
      tester,
    ) async {
      String? submittedPassword;

      await openBottomSheet(
        tester,
        onPressed: (password) {
          submittedPassword = password;
        },
      );

      final context = tester.element(find.byType(ResetPasswordBottomSheet));

      await tester.enterText(find.byType(EditableText).first, 'Password123');

      await tester.enterText(find.byType(EditableText).last, 'Password123');

      await tester.tap(find.text(Translations.of(context).reset).last);
      await tester.pumpAndSettle();

      expect(submittedPassword, 'Password123');
    });

    testWidgets('trims password before calling onPressed', (tester) async {
      String? submittedPassword;

      await openBottomSheet(
        tester,
        onPressed: (password) {
          submittedPassword = password;
        },
      );

      final context = tester.element(find.byType(ResetPasswordBottomSheet));

      await tester.enterText(
        find.byType(EditableText).first,
        '  Password123  ',
      );

      await tester.enterText(find.byType(EditableText).last, 'Password123');

      await tester.tap(find.text(Translations.of(context).reset).last);
      await tester.pumpAndSettle();

      expect(submittedPassword, 'Password123');
    });

    testWidgets('uses white background and rounded top corners', (
      tester,
    ) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(ResetPasswordBottomSheet),
              matching: find.byType(Container),
            )
            .first,
      );

      final decoration = container.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.white);
      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(24)),
      );
    });

  
testWidgets('closes the bottom sheet when popped', (tester) async {
  await openBottomSheet(
    tester,
    onPressed: (_) {},
  );

  expect(find.byType(ResetPasswordBottomSheet), findsOneWidget);

  final context = tester.element(
    find.byType(ResetPasswordBottomSheet),
  );

  Navigator.of(context).pop();

  await tester.pumpAndSettle();

  expect(find.byType(ResetPasswordBottomSheet), findsNothing);
});
  });
}
