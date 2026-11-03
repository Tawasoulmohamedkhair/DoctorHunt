import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widget/doctors_error_state.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    String message = 'Unable to load doctors',
    VoidCallback? onRetry,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: DoctorsErrorState(
              message: message,
              onRetry: onRetry ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  group('DoctorsErrorState', () {
    testWidgets('displays the error message', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(message: 'Failed to load doctors'),
      );

      expect(find.text('Failed to load doctors'), findsOneWidget);
    });

    testWidgets('displays translated error title', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorsErrorState));
      final t = Translations.of(context);

      final titleFinder = find.descendant(
        of: find.byType(DoctorsErrorState),
        matching: find.text(t.error),
      );

      expect(titleFinder, findsOneWidget);
    });

    testWidgets('displays translated retry label', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorsErrorState));
      final t = Translations.of(context);

      expect(find.text(t.retry), findsOneWidget);
    });

    testWidgets('displays error icon', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('uses the expected error icon color', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.error_outline_rounded),
      );

      expect(icon.color, Colors.redAccent);
    });

    testWidgets('uses responsive icon size', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorsErrorState));
      final icon = tester.widget<Icon>(
        find.byIcon(Icons.error_outline_rounded),
      );

      expect(icon.size, context.r(40));
    });

    testWidgets('uses responsive title font size', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorsErrorState));
      final t = Translations.of(context);

      final title = tester.widget<Text>(
        find.descendant(
          of: find.byType(DoctorsErrorState),
          matching: find.text(t.error),
        ),
      );

      expect(title.style?.fontSize, context.sp(16));
      expect(title.style?.color, AppColors.slate);
      expect(title.textAlign, TextAlign.center);
      expect(title.style?.fontWeight, FontWeight.w700);
    });

    testWidgets('uses responsive message font size', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(message: 'Unable to load doctors'),
      );

      final context = tester.element(find.byType(DoctorsErrorState));

      final message = tester.widget<Text>(find.text('Unable to load doctors'));

      expect(message.style?.fontSize, context.sp(12));
      expect(message.style?.color, AppColors.slateBlue);
      expect(message.textAlign, TextAlign.center);
    });

    testWidgets('calls onRetry when retry button is tapped', (tester) async {
      var retryCalled = false;

      await tester.pumpWidget(
        buildTestWidget(onRetry: () => retryCalled = true),
      );

      final context = tester.element(find.byType(DoctorsErrorState));
      final t = Translations.of(context);

      await tester.tap(find.text(t.retry));
      await tester.pump();

      expect(retryCalled, isTrue);
    });

    testWidgets('centers the error state', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final paddingFinder = find.descendant(
        of: find.byType(DoctorsErrorState),
        matching: find.byType(Padding),
      );

      final centerFinder = find.ancestor(
        of: paddingFinder,
        matching: find.byType(Center),
      );

      expect(centerFinder, findsWidgets);

      final center = tester.widget<Center>(centerFinder.first);

      expect(center.alignment, Alignment.center);
    });

    testWidgets('uses centered text alignment for both messages', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(message: 'Network error'));

      final context = tester.element(find.byType(DoctorsErrorState));
      final t = Translations.of(context);

      final title = tester.widget<Text>(find.text(t.error));
      final message = tester.widget<Text>(find.text('Network error'));

      expect(title.textAlign, TextAlign.center);
      expect(message.textAlign, TextAlign.center);
    });
  });
}
