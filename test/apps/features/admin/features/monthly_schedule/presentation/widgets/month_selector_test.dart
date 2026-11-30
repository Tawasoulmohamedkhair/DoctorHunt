import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/month_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('MonthSelector', () {
    final month = DateTime(2026, 11);

    Widget createWidget({
      DateTime? selectedMonth,
      bool isLoading = false,
      VoidCallback? onPrevious,
      VoidCallback? onNext,
      Locale locale = const Locale('en'),
    }) {
      return MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: MonthSelector(
            month: selectedMonth ?? month,
            isLoading: isLoading,
            onPrevious: onPrevious ?? () {},
            onNext: onNext ?? () {},
          ),
        ),
      );
    }

    testWidgets('displays the selected month and year', (tester) async {
      await tester.pumpWidget(createWidget());

      final expected = DateFormat('MMMM yyyy', 'en').format(month);

      expect(find.text(expected), findsOneWidget);
    });

    testWidgets('calls onPrevious when previous button is tapped', (
      tester,
    ) async {
      var called = false;

      await tester.pumpWidget(createWidget(onPrevious: () => called = true));

      final buttons = find.byType(IconButton);

      expect(buttons, findsNWidgets(2));

      await tester.tap(buttons.at(0));
      await tester.pump();

      expect(called, isTrue);
    });

    testWidgets('calls onNext when next button is tapped', (tester) async {
      var called = false;

      await tester.pumpWidget(createWidget(onNext: () => called = true));

      final buttons = find.byType(IconButton);

      expect(buttons, findsNWidgets(2));

      await tester.tap(buttons.at(1));
      await tester.pump();

      expect(called, isTrue);
    });

    testWidgets('disables navigation buttons while loading', (tester) async {
      await tester.pumpWidget(createWidget(isLoading: true));

      final buttons = tester.widgetList<IconButton>(find.byType(IconButton));

      expect(buttons, hasLength(2));

      for (final button in buttons) {
        expect(button.onPressed, isNull);
      }
    });

    testWidgets('keeps navigation buttons enabled when not loading', (
      tester,
    ) async {
      await tester.pumpWidget(createWidget());

      final buttons = tester.widgetList<IconButton>(find.byType(IconButton));

      expect(buttons, hasLength(2));

      for (final button in buttons) {
        expect(button.onPressed, isNotNull);
      }
    });

    testWidgets('formats the month using the selected locale', (tester) async {
      await tester.pumpWidget(createWidget(locale: const Locale('ar')));

      final expected = DateFormat('MMMM yyyy', 'ar').format(month);

      expect(find.text(expected), findsOneWidget);
    });
  });
}
