import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/presentation/widgets/monthly_schedule_error_view.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget createWidget({required VoidCallback onRetry}) {
    return TranslationProvider(
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(body: MonthlyScheduleErrorView(onRetry: onRetry)),
      ),
    );
  }

  group('MonthlyScheduleErrorView', () {
    testWidgets('displays the error icon', (tester) async {
      await tester.pumpWidget(createWidget(onRetry: () {}));

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('displays the localized error message', (tester) async {
      await tester.pumpWidget(createWidget(onRetry: () {}));

      expect(find.text(t.unableToLoadMonthlySchedule), findsOneWidget);
    });

    testWidgets('displays the retry button', (tester) async {
      await tester.pumpWidget(createWidget(onRetry: () {}));

      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text(t.retry), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('calls onRetry when retry button is tapped', (tester) async {
      var retryCount = 0;

      await tester.pumpWidget(
        createWidget(
          onRetry: () {
            retryCount++;
          },
        ),
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(retryCount, 1);
    });
  });
}
