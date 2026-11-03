
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widget/doctor_status_badge.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    required bool isActive,
    bool compact = false,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Scaffold(
          body: Center(
            child: DoctorStatusBadge(
              isActive: isActive,
              compact: compact,
            ),
          ),
        ),
      ),
    );
  }

  group('DoctorStatusBadge', () {
    testWidgets('displays active translated text', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: true),
      );

      final context = tester.element(
        find.byType(DoctorStatusBadge),
      );
      final t = Translations.of(context);

      expect(find.text(t.active), findsOneWidget);
    });

    testWidgets('displays inactive translated text', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: false),
      );

      final context = tester.element(
        find.byType(DoctorStatusBadge),
      );
      final t = Translations.of(context);

      expect(find.text(t.inactive), findsOneWidget);
    });

    testWidgets('uses expected active text color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: true),
      );

      final textWidget = tester.widget<Text>(
        find.text(
          Translations.of(
            tester.element(find.byType(DoctorStatusBadge)),
          ).active,
        ),
      );

      expect(textWidget.style?.color, AppColors.success);
    });

    testWidgets('uses expected inactive text color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: false),
      );

      final textWidget = tester.widget<Text>(
        find.text(
          Translations.of(
            tester.element(find.byType(DoctorStatusBadge)),
          ).inactive,
        ),
      );

      expect(
        textWidget.style?.color,
        const Color(0xFFEF4444),
      );
    });

    testWidgets('uses expected active background color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: true),
      );

      final badgeContainer = tester.widget<Container>(
        find.descendant(
          of: find.byType(DoctorStatusBadge),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).color ==
                    AppColors.surfaceMint,
          ),
        ),
      );

      final decoration = badgeContainer.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.surfaceMint);
    });

    testWidgets('uses expected inactive background color', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: false),
      );

      final badgeContainer = tester.widget<Container>(
        find.descendant(
          of: find.byType(DoctorStatusBadge),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).color ==
                    const Color(0xFFFEECEC),
          ),
        ),
      );

      final decoration = badgeContainer.decoration! as BoxDecoration;

      expect(
        decoration.color,
        const Color(0xFFFEECEC),
      );
    });

    testWidgets('uses success color for active status dot', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: true),
      );

      final dot = tester.widget<Container>(
        find.descendant(
          of: find.byType(DoctorStatusBadge),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).shape ==
                    BoxShape.circle,
          ),
        ),
      );

      final decoration = dot.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.success);
    });

    testWidgets('uses red color for inactive status dot', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: false),
      );

      final dot = tester.widget<Container>(
        find.descendant(
          of: find.byType(DoctorStatusBadge),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).shape ==
                    BoxShape.circle,
          ),
        ),
      );

      final decoration = dot.decoration! as BoxDecoration;

      expect(
        decoration.color,
        const Color(0xFFEF4444),
      );
    });

  
testWidgets('uses normal text size when compact is false', (
  tester,
) async {
  await tester.pumpWidget(
    buildTestWidget(
      isActive: true,
      compact: false,
    ),
  );

  final context = tester.element(
    find.byType(DoctorStatusBadge),
  );

  final textWidget = tester.widget<Text>(
    find.text(Translations.of(context).active),
  );

  expect(
    textWidget.style?.fontSize,
    context.sp(12),
  );
});

testWidgets('uses compact text size when compact is true', (
  tester,
) async {
  await tester.pumpWidget(
    buildTestWidget(
      isActive: true,
      compact: true,
    ),
  );

  final context = tester.element(
    find.byType(DoctorStatusBadge),
  );

  final textWidget = tester.widget<Text>(
    find.text(Translations.of(context).active),
  );

  expect(
    textWidget.style?.fontSize,
    context.sp(10),
  );
});

testWidgets('uses normal dot dimensions when compact is false', (
  tester,
) async {
  await tester.pumpWidget(
    buildTestWidget(
      isActive: true,
      compact: false,
    ),
  );

  final context = tester.element(
    find.byType(DoctorStatusBadge),
  );

  final dotFinder = find.descendant(
    of: find.byType(DoctorStatusBadge),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).shape ==
              BoxShape.circle,
    ),
  );

  expect(
    tester.getSize(dotFinder).width,
    context.w(7),
  );

  expect(
    tester.getSize(dotFinder).height,
    context.w(7),
  );
});

testWidgets('uses compact dot dimensions when compact is true', (
  tester,
) async {
  await tester.pumpWidget(
    buildTestWidget(
      isActive: true,
      compact: true,
    ),
  );

  final context = tester.element(
    find.byType(DoctorStatusBadge),
  );

  final dotFinder = find.descendant(
    of: find.byType(DoctorStatusBadge),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).shape ==
              BoxShape.circle,
    ),
  );

  expect(
    tester.getSize(dotFinder).width,
    context.w(6),
  );

  expect(
    tester.getSize(dotFinder).height,
    context.w(6),
  );
});

    testWidgets('uses minimum row width', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: true),
      );

      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(DoctorStatusBadge),
          matching: find.byType(Row),
        ),
      );

      expect(row.mainAxisSize, MainAxisSize.min);
    });

    testWidgets('renders badge inside a container', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isActive: true),
      );

      expect(
        find.descendant(
          of: find.byType(DoctorStatusBadge),
          matching: find.byType(Container),
        ),
        findsNWidgets(2),
      );
    });
  });
}
