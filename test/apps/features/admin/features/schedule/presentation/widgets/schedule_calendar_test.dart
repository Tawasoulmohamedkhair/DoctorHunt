import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_calendar.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  final selectedMonth = DateTime(2026, 10, 1);
  final selectedDate = DateTime(2026, 10, 5);

  Widget buildTestWidget({
    ScheduleState state = const ScheduleState(),
    List<Map<String, dynamic>> sourceRows = const [],
    bool isBusy = false,
    ValueChanged<DateTime>? onDaySelected,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: ScheduleCalendar(
            selectedMonth: selectedMonth,
            selectedDate: selectedDate,
            state: state,
            sourceRows: sourceRows,
            isBusy: isBusy,
            onDaySelected: onDaySelected ?? (_) {},
          ),
        ),
      ),
    );
  }

  group('ScheduleCalendar', () {
    testWidgets('renders the calendar', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(ScheduleCalendar), findsOneWidget);
      expect(find.byType(TableCalendar<void>), findsOneWidget);
    });

    testWidgets('renders calendar legend labels', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text(t.workingDay), findsOneWidget);
      expect(find.text(t.clinicClosed), findsOneWidget);
      expect(find.text(t.available), findsOneWidget);
    });

    testWidgets('displays the selected date', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('calls onDaySelected when a date is tapped', (tester) async {
      DateTime? selected;

      await tester.pumpWidget(
        buildTestWidget(onDaySelected: (date) => selected = date),
      );

      await tester.tap(find.text('6'));
      await tester.pump();

      expect(selected, DateTime(2026, 10, 6));
    });

    testWidgets('does not call onDaySelected when calendar is busy', (
      tester,
    ) async {
      DateTime? selected;

      await tester.pumpWidget(
        buildTestWidget(isBusy: true, onDaySelected: (date) => selected = date),
      );

      await tester.tap(find.text('6'));
      await tester.pump();

      expect(selected, isNull);
    });

    testWidgets('displays working day indicator for dates in sourceRows', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          sourceRows: [
            {'work_date': '2026-10-06'},
          ],
        ),
      );

      final dayFinder = find.text('6');

      expect(dayFinder, findsOneWidget);
      expect(
        find.descendant(
          of: find
              .ancestor(of: dayFinder, matching: find.byType(Container))
              .first,
          matching: find.byIcon(Icons.check_circle),
        ),
        findsOneWidget,
      );
    });
    testWidgets('displays closed day indicator when clinic is closed', (
      tester,
    ) async {
      final state = ScheduleState(operatingHours: []);

      await tester.pumpWidget(buildTestWidget(state: state));

      final closedDayIndicators = find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).shape == BoxShape.circle,
      );

      expect(closedDayIndicators, findsWidgets);
    });

    testWidgets('does not allow horizontal calendar navigation', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final calendar = tester.widget<TableCalendar<void>>(
        find.byType(TableCalendar<void>),
      );

      expect(calendar.availableGestures, AvailableGestures.none);
    });

    testWidgets('uses the provided selected month as focused day', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final calendar = tester.widget<TableCalendar<void>>(
        find.byType(TableCalendar<void>),
      );

      expect(calendar.focusedDay.year, selectedMonth.year);
      expect(calendar.focusedDay.month, selectedMonth.month);
      expect(calendar.focusedDay.day, selectedMonth.day);
    });
  });
}
