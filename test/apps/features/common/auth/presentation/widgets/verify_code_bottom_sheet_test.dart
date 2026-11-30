
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/verify_code_bottom_sheet.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinput/pinput.dart';

void main() {
  Widget buildTestWidget({
    required ValueChanged<String> onPressed,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showVerifyCodeBottomSheet(
                  context,
                  onPressed: onPressed,
                );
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
    await tester.pumpWidget(
      buildTestWidget(onPressed: onPressed),
    );

    await tester.tap(find.text('Open Bottom Sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  group('VerifyCodeBottomSheet', () {
    testWidgets('displays title and description', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final context = tester.element(
        find.byType(VerifyCodeBottomSheet),
      );

      expect(
        find.text(Translations.of(context).enterDigit),
        findsOneWidget,
      );

      expect(
        find.text(Translations.of(context).enterReceivedDigit),
        findsOneWidget,
      );
    });

    testWidgets('displays Pinput widget', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      expect(find.byType(Pinput), findsOneWidget);
    });

    testWidgets('uses six digit input length', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final pinput = tester.widget<Pinput>(
        find.byType(Pinput),
      );

      expect(pinput.length, 6);
    });

    testWidgets('uses numeric keyboard type', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final pinput = tester.widget<Pinput>(
        find.byType(Pinput),
      );

      expect(pinput.keyboardType, TextInputType.number);
    });

    testWidgets('enables autofocus', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final pinput = tester.widget<Pinput>(
        find.byType(Pinput),
      );

      expect(pinput.autofocus, isTrue);
    });

    testWidgets('does not call onPressed when code is empty', (
      tester,
    ) async {
      var callbackCalled = false;

      await openBottomSheet(
        tester,
        onPressed: (_) => callbackCalled = true,
      );

      final context = tester.element(
        find.byType(VerifyCodeBottomSheet),
      );

      await tester.tap(
        find.text(Translations.of(context).kContinue),
      );

      await tester.pump();

      expect(callbackCalled, isFalse);
    });

    testWidgets('does not call onPressed when code has fewer than six digits', (
      tester,
    ) async {
      String? submittedCode;

      await openBottomSheet(
        tester,
        onPressed: (code) => submittedCode = code,
      );

      await tester.enterText(
        find.byType(EditableText),
        '12345',
      );

      final context = tester.element(
        find.byType(VerifyCodeBottomSheet),
      );

      await tester.tap(
        find.text(Translations.of(context).kContinue),
      );

      await tester.pump();

      expect(submittedCode, isNull);
    });

    testWidgets('calls onPressed with code when six digits are entered', (
      tester,
    ) async {
      String? submittedCode;

      await openBottomSheet(
        tester,
        onPressed: (code) => submittedCode = code,
      );

      await tester.enterText(
        find.byType(EditableText),
        '123456',
      );

      final context = tester.element(
        find.byType(VerifyCodeBottomSheet),
      );

      await tester.tap(
        find.text(Translations.of(context).kContinue),
      );

      await tester.pump();

      expect(submittedCode, '123456');
    });

    testWidgets('uses white background and rounded top corners', (
      tester,
    ) async {
      await openBottomSheet(tester, onPressed: (_) {});

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(VerifyCodeBottomSheet),
              matching: find.byType(Container),
            )
            .first,
      );

      final decoration = container.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.white);

      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      );
    });

    testWidgets('closes the bottom sheet when popped', (tester) async {
      await openBottomSheet(tester, onPressed: (_) {});

      expect(
        find.byType(VerifyCodeBottomSheet),
        findsOneWidget,
      );

      final context = tester.element(
        find.byType(VerifyCodeBottomSheet),
      );

      Navigator.of(context).pop();

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.byType(VerifyCodeBottomSheet),
        findsNothing,
      );
    });
  });
}
