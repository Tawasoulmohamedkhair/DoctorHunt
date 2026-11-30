import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_calendar_day.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_calendar_grid.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  Widget createWidget({
    required DateTime month,
    required List<MonthlyCalendarDay> days,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: SizedBox(
            width: 350,
            child: MonthlyCalendarGrid(month: month, days: days),
          ),
        ),
      ),
    );
  }

  List<MonthlyCalendarDay> createDays(DateTime month) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    return List.generate(daysInMonth, (index) {
      final date = DateTime(month.year, month.month, index + 1);

      return MonthlyCalendarDay(date: date, entries: const []);
    });
  }

  group('MonthlyCalendarGrid', () {
    testWidgets('displays all seven weekday headers in Sunday-first order', (
      tester,
    ) async {
      final month = DateTime(2026, 11);

      await tester.pumpWidget(
        createWidget(month: month, days: createDays(month)),
      );

      final expectedWeekdays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
      final occurrences = <String, int>{};
      final actualPositions = <double>[];

      for (final weekday in expectedWeekdays) {
        final occurrence = occurrences[weekday] ?? 0;
        occurrences[weekday] = occurrence + 1;

        final finder = find.text(weekday).at(occurrence);

        expect(finder, findsOneWidget);

        actualPositions.add(tester.getCenter(finder).dx);
      }

      expect(actualPositions, orderedEquals([...actualPositions]..sort()));
    });

    testWidgets('displays every day of the selected month', (tester) async {
      final month = DateTime(2026, 11);

      await tester.pumpWidget(
        createWidget(month: month, days: createDays(month)),
      );

      for (var day = 1; day <= 30; day++) {
        expect(find.text('$day'), findsOneWidget);
      }
    });

    testWidgets('places the first day according to the weekday offset', (
      tester,
    ) async {
      // May 2026 starts on Friday.
      final month = DateTime(2026, 5);

      await tester.pumpWidget(
        createWidget(month: month, days: createDays(month)),
      );

      final firstDay = tester.getTopLeft(find.text('1'));
      final weekdayHeader = tester.getTopLeft(find.text('F'));

      // The first day should be in Friday's column.
      expect(firstDay.dx, greaterThan(weekdayHeader.dx));
    });

    testWidgets('opens day details when a calendar day is tapped', (
      tester,
    ) async {
      final month = DateTime(2026, 11);

      await tester.pumpWidget(
        createWidget(month: month, days: createDays(month)),
      );

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
    });
  });
}
