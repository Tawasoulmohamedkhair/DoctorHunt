import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/schedule_legend.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createWidget() {
    return TranslationProvider(
      child: const MaterialApp(home: Scaffold(body: ScheduleLegend())),
    );
  }

  group('ScheduleLegend', () {
    testWidgets('displays the published label', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text(t.published), findsOneWidget);
    });

    testWidgets('displays the draft label', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text(t.draft), findsOneWidget);
    });

    testWidgets('displays exactly two legend labels', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text(t.published), findsOneWidget);
      expect(find.text(t.draft), findsOneWidget);
    });

    testWidgets('displays a primary dark dot for published status', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      final publishedDot = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color ==
                AppColors.primaryDark &&
            (widget.decoration as BoxDecoration).shape == BoxShape.circle,
      );

      expect(publishedDot, findsOneWidget);
    });

    testWidgets('displays a yellow dot for draft status', (tester) async {
      await tester.pumpWidget(createWidget());

      final draftDot = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == AppColors.yellow &&
            (widget.decoration as BoxDecoration).shape == BoxShape.circle,
      );

      expect(draftDot, findsOneWidget);
    });

    testWidgets('displays exactly two circular status dots', (tester) async {
      await tester.pumpWidget(createWidget());

      final dots = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).shape == BoxShape.circle,
      );

      expect(dots, findsNWidgets(2));
    });
  });
}
