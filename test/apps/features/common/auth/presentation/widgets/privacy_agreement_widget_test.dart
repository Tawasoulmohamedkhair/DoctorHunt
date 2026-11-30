
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/widgets/privacy_agreement_widget.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: PrivacyAgreementWidget(
            value: value,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  group('PrivacyAgreementWidget', () {
    testWidgets('displays the translated privacy agreement text', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final context = tester.element(
        find.byType(PrivacyAgreementWidget),
      );

      expect(
        find.text(Translations.of(context).agreeAndPrivacy),
        findsOneWidget,
      );
    });

    testWidgets('displays unchecked checkbox when value is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final checkbox = tester.widget<Checkbox>(
        find.byType(Checkbox),
      );

      expect(checkbox.value, isFalse);
    });

    testWidgets('displays checked checkbox when value is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: true,
          onChanged: (_) {},
        ),
      );

      final checkbox = tester.widget<Checkbox>(
        find.byType(Checkbox),
      );

      expect(checkbox.value, isTrue);
    });

    testWidgets('calls onChanged with true when unchecked text is tapped', (
      tester,
    ) async {
      bool? changedValue;

      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (value) => changedValue = value,
        ),
      );

      final context = tester.element(
        find.byType(PrivacyAgreementWidget),
      );

      await tester.tap(
        find.text(Translations.of(context).agreeAndPrivacy),
      );

      expect(changedValue, isTrue);
    });

    testWidgets('calls onChanged with false when checked text is tapped', (
      tester,
    ) async {
      bool? changedValue;

      await tester.pumpWidget(
        buildTestWidget(
          value: true,
          onChanged: (value) => changedValue = value,
        ),
      );

      final context = tester.element(
        find.byType(PrivacyAgreementWidget),
      );

      await tester.tap(
        find.text(Translations.of(context).agreeAndPrivacy),
      );

      expect(changedValue, isFalse);
    });

    testWidgets('calls onChanged when checkbox is tapped', (
      tester,
    ) async {
      bool? changedValue;

      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (value) => changedValue = value,
        ),
      );

      await tester.tap(find.byType(Checkbox));

      expect(changedValue, isTrue);
    });

    testWidgets('uses the primary color for the active checkbox', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: true,
          onChanged: (_) {},
        ),
      );

      final checkbox = tester.widget<Checkbox>(
        find.byType(Checkbox),
      );

      expect(checkbox.activeColor, AppColors.primary);
    });

    testWidgets('uses compact visual density for the checkbox', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final checkbox = tester.widget<Checkbox>(
        find.byType(Checkbox),
      );

      expect(checkbox.visualDensity, VisualDensity.compact);
    });

    testWidgets('uses shrink wrapped tap target for the checkbox', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final checkbox = tester.widget<Checkbox>(
        find.byType(Checkbox),
      );

      expect(
        checkbox.materialTapTargetSize,
        MaterialTapTargetSize.shrinkWrap,
      );
    });

    testWidgets('uses the expected description text style', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final context = tester.element(
        find.byType(PrivacyAgreementWidget),
      );

      final description = tester.widget<Text>(
        find.text(Translations.of(context).agreeAndPrivacy),
      );

      expect(description.style, context.regular12textSub);
    });

    testWidgets('uses responsive dimensions for checkbox container', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final context = tester.element(
        find.byType(PrivacyAgreementWidget),
      );

      final checkboxContainer = tester.widget<SizedBox>(
        find.ancestor(
          of: find.byType(Checkbox),
          matching: find.byType(SizedBox),
        ).first,
      );

      expect(checkboxContainer.width, context.w(22));
      expect(checkboxContainer.height, context.w(22));
    });

    testWidgets('uses responsive spacing between checkbox and text', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final context = tester.element(
        find.byType(PrivacyAgreementWidget),
      );

      final sizedBoxes = tester.widgetList<SizedBox>(
        find.descendant(
          of: find.byType(PrivacyAgreementWidget),
          matching: find.byType(SizedBox),
        ),
      );

      expect(
        sizedBoxes.any(
          (box) => box.width == context.w(8),
        ),
        isTrue,
      );
    });

    testWidgets('uses start alignment for row children', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          value: false,
          onChanged: (_) {},
        ),
      );

      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(PrivacyAgreementWidget),
          matching: find.byType(Row),
        ),
      );

      expect(
        row.crossAxisAlignment,
        CrossAxisAlignment.start,
      );
    });
  });
}
