
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_app_text_field.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/auth_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    required ValueChanged<String> onPressed,
    String title = 'Reset Password',
    String description = 'Enter your email address',
    String hintText = 'Email address',
    String buttonText = 'Continue',
    Widget? fieldSuffix,
    String? Function(String?)? validator,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () {
              showAuthBottomSheet(
                context,
                title: title,
                description: description,
                hintText: hintText,
                buttonText: buttonText,
                fieldSuffix: fieldSuffix,
                validator: validator,
                onPressed: onPressed,
              );
            },
            child: const Text('Open Bottom Sheet'),
          ),
        ),
      ),
    );
  }

  Future<void> openBottomSheet(
    WidgetTester tester, {
    required ValueChanged<String> onPressed,
    String title = 'Reset Password',
    String description = 'Enter your email address',
    String hintText = 'Email address',
    String buttonText = 'Continue',
    Widget? fieldSuffix,
    String? Function(String?)? validator,
  }) async {
    await tester.pumpWidget(
      buildTestWidget(
        onPressed: onPressed,
        title: title,
        description: description,
        hintText: hintText,
        buttonText: buttonText,
        fieldSuffix: fieldSuffix,
        validator: validator,
      ),
    );

    await tester.tap(find.text('Open Bottom Sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  group('AuthBottomSheet', () {
    testWidgets('displays title and description', (tester) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
      );

      expect(find.text('Reset Password'), findsOneWidget);
      expect(find.text('Enter your email address'), findsOneWidget);
    });

    testWidgets('displays custom title and description', (
      tester,
    ) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
        title: 'Forgot Password',
        description: 'We will send you a verification code',
      );

      expect(find.text('Forgot Password'), findsOneWidget);
      expect(
        find.text('We will send you a verification code'),
        findsOneWidget,
      );
    });

    testWidgets('displays the text field with the provided hint', (
      tester,
    ) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
      );

      expect(find.byType(CustomAppTextField), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
    });

    testWidgets('displays the provided button text', (tester) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
      );

      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('displays custom button text', (tester) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
        buttonText: 'Verify Email',
      );

      expect(find.text('Verify Email'), findsOneWidget);
    });

    testWidgets('displays the provided field suffix', (tester) async {
      const suffix = Icon(
        Icons.email_outlined,
        key: Key('email-suffix'),
      );

      await openBottomSheet(
        tester,
        onPressed: (_) {},
        fieldSuffix: suffix,
      );

      expect(find.byKey(const Key('email-suffix')), findsOneWidget);
    });

    testWidgets('uses email field type', (tester) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
      );

      final textField = tester.widget<CustomAppTextField>(
        find.byType(CustomAppTextField),
      );

      expect(textField.type, AppTextFieldType.email);
    });

    testWidgets('uses done as text input action', (tester) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
      );

      final textField = tester.widget<CustomAppTextField>(
        find.byType(CustomAppTextField),
      );

      expect(textField.textInputAction, TextInputAction.done);
    });

    testWidgets('does not call onPressed when validation fails', (
      tester,
    ) async {
      var callbackCalled = false;

      await openBottomSheet(
        tester,
        onPressed: (_) => callbackCalled = true,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Email is required';
          }
          return null;
        },
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(callbackCalled, isFalse);
      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('does not call onPressed when email is invalid', (
      tester,
    ) async {
      var callbackCalled = false;

      await openBottomSheet(
        tester,
        onPressed: (_) => callbackCalled = true,
        validator: (value) {
          if (value == null || !value.contains('@')) {
            return 'Invalid email';
          }
          return null;
        },
      );

      await tester.enterText(
        find.byType(EditableText),
        'invalid-email',
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(callbackCalled, isFalse);
      expect(find.text('Invalid email'), findsOneWidget);
    });

    testWidgets('calls onPressed with valid input', (tester) async {
      String? submittedValue;

      await openBottomSheet(
        tester,
        onPressed: (value) => submittedValue = value,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Email is required';
          }
          return null;
        },
      );

      await tester.enterText(
        find.byType(EditableText),
        'user@example.com',
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(submittedValue, 'user@example.com');
    });

    testWidgets('trims input before calling onPressed', (tester) async {
      String? submittedValue;

      await openBottomSheet(
        tester,
        onPressed: (value) => submittedValue = value,
      );

      await tester.enterText(
        find.byType(EditableText),
        '  user@example.com  ',
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(submittedValue, 'user@example.com');
    });

    testWidgets('does not call onPressed when input is empty', (
      tester,
    ) async {
      var callbackCalled = false;

      await openBottomSheet(
        tester,
        onPressed: (_) => callbackCalled = true,
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(callbackCalled, isFalse);
    });

    testWidgets('uses the expected bottom sheet background color', (
      tester,
    ) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
      );

      final context = tester.element(
        find.byType(AuthBottomSheet),
      );

      final bottomSheet = context.findAncestorWidgetOfExactType<BottomSheet>();

      expect(bottomSheet, isNotNull);
      expect(bottomSheet!.backgroundColor, AppColors.white);
    });

    testWidgets('uses rounded top corners', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final context = tester.element(find.byType(AuthBottomSheet));

      final bottomSheet = tester.widget<BottomSheet>(find.byType(BottomSheet));

      final shape = bottomSheet.shape as RoundedRectangleBorder;

      expect(
        shape.borderRadius,
        BorderRadius.vertical(top: Radius.circular(context.r(24))),
      );
    });

    testWidgets('closes the bottom sheet when popped', (tester) async {
      await openBottomSheet(
        tester,
        onPressed: (_) {},
      );

      expect(find.byType(AuthBottomSheet), findsOneWidget);

      final context = tester.element(
        find.byType(AuthBottomSheet),
      );

      Navigator.of(context).pop();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(AuthBottomSheet), findsNothing);
    });
  });
}
