
import 'package:doctor_hunt/apps/features/admin/features/schedule/presentation/widgets/schedule_info_banner.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({required bool isPublished}) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: ScheduleInfoBanner(isPublished: isPublished),
          ),
        ),
      ),
    );
  }

  group('ScheduleInfoBanner', () {
    testWidgets('displays published schedule message', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isPublished: true),
      );

      final context = tester.element(
        find.byType(ScheduleInfoBanner),
      );
      final t = Translations.of(context);

      expect(find.text(t.publishedScheduleProtected), findsOneWidget);
    });

    testWidgets('displays draft schedule message', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isPublished: false),
      );

      final context = tester.element(
        find.byType(ScheduleInfoBanner),
      );
      final t = Translations.of(context);

      expect(find.text(t.addWorkingDaysDraft), findsOneWidget);
    });

    testWidgets('displays information icon', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isPublished: true),
      );

      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('uses success color for information icon', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isPublished: true),
      );

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.info_outline),
      );

      expect(icon.color, AppColors.success);
    });

    testWidgets('renders inside a decorated container', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(isPublished: true),
      );

      final banner = tester.widget<Container>(
        find.descendant(
          of: find.byType(ScheduleInfoBanner),
          matching: find.byType(Container),
        ).first,
      );

      final decoration = banner.decoration as BoxDecoration;

      expect(decoration.color, AppColors.white);
      expect(decoration.borderRadius, BorderRadius.circular(12));
    });

    testWidgets('uses expanded text to prevent horizontal overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(isPublished: false),
      );

      expect(
        find.descendant(
          of: find.byType(ScheduleInfoBanner),
          matching: find.byType(Expanded),
        ),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
