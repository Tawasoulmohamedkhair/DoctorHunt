
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_month_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    String monthLabel = 'October 2026',
    bool isBusy = false,
    VoidCallback? onPrevious,
    VoidCallback? onNext,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: ScheduleMonthSelector(
          monthLabel: monthLabel,
          isBusy: isBusy,
          onPrevious: onPrevious ?? () {},
          onNext: onNext ?? () {},
        ),
      ),
    );
  }

  group('ScheduleMonthSelector', () {
    testWidgets('displays the month label', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(monthLabel: 'October 2026'),
      );

      expect(find.text('October 2026'), findsOneWidget);
    });

    testWidgets('displays previous and next buttons', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('calls onPrevious when previous button is tapped', (
      tester,
    ) async {
      var previousCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          onPrevious: () => previousCalled = true,
        ),
      );

      await tester.tap(find.byIcon(Icons.chevron_left));

      expect(previousCalled, isTrue);
    });

    testWidgets('calls onNext when next button is tapped', (
      tester,
    ) async {
      var nextCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          onNext: () => nextCalled = true,
        ),
      );

      await tester.tap(find.byIcon(Icons.chevron_right));

      expect(nextCalled, isTrue);
    });

    testWidgets('disables both buttons when busy', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isBusy: true),
      );

      final previousButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.chevron_left),
          matching: find.byType(IconButton),
        ),
      );

      final nextButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.chevron_right),
          matching: find.byType(IconButton),
        ),
      );

      expect(previousButton.onPressed, isNull);
      expect(nextButton.onPressed, isNull);
    });

    testWidgets('does not call callbacks when busy', (tester) async {
      var previousCalled = false;
      var nextCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          isBusy: true,
          onPrevious: () => previousCalled = true,
          onNext: () => nextCalled = true,
        ),
      );

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.tap(find.byIcon(Icons.chevron_right));

      expect(previousCalled, isFalse);
      expect(nextCalled, isFalse);
    });

    testWidgets('renders without layout exceptions', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(tester.takeException(), isNull);
    });
  });
}
