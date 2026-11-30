
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_statistics.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    int activeDoctors = 5,
    int totalDoctors = 12,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: DoctorStatistics(
                activeDoctors: activeDoctors,
                totalDoctors: totalDoctors,
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('DoctorStatistics', () {
    testWidgets('displays translated statistics titles', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorStatistics));
      final t = Translations.of(context);

      expect(find.text(t.activeDoctors), findsOneWidget);
      expect(find.text(t.totalDoctors), findsOneWidget);
    });

    testWidgets('displays active and total doctors values', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          activeDoctors: 5,
          totalDoctors: 12,
        ),
      );

      expect(find.text('5'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('displays zero values correctly', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          activeDoctors: 0,
          totalDoctors: 0,
        ),
      );

      expect(find.text('0'), findsNWidgets(2));
    });

    testWidgets('displays custom statistics values', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          activeDoctors: 25,
          totalDoctors: 100,
        ),
      );

      expect(find.text('25'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
    });

    testWidgets('uses a Row layout with two Expanded cards', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(DoctorStatistics),
          matching: find.byType(Row),
        ),
      );

      expect(row.children, hasLength(3));
      expect(row.children[0], isA<Expanded>());
      expect(row.children[1], isA<SizedBox>());
      expect(row.children[2], isA<Expanded>());
    });

    testWidgets('uses responsive spacing between statistic cards', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorStatistics));

      final row = tester.widget<Row>(
        find.descendant(
          of: find.byType(DoctorStatistics),
          matching: find.byType(Row),
        ),
      );

      final spacing = row.children[1] as SizedBox;

      expect(spacing.width, context.w(12));
    });

    testWidgets('uses white background for statistic cards', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(DoctorStatistics),
          matching: find.byType(Container),
        ),
      );

      final statisticCards = containers.where(
        (container) =>
            container.decoration is BoxDecoration &&
            (container.decoration as BoxDecoration).color == AppColors.white,
      );

      expect(statisticCards, hasLength(2));
    });

    testWidgets('uses responsive title and value font sizes', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(find.byType(DoctorStatistics));
      final t = Translations.of(context);

      final title = tester.widget<Text>(
        find.text(t.activeDoctors),
      );

      final value = tester.widget<Text>(
        find.text('5'),
      );

      expect(title.style?.fontSize, context.sp(11));
      expect(title.style?.color, AppColors.slateBlue);

      expect(value.style?.fontSize, context.sp(18));
      expect(value.style?.color, AppColors.slate);
    });

    testWidgets('uses start alignment for statistic card content', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final columns = tester.widgetList<Column>(
        find.descendant(
          of: find.byType(DoctorStatistics),
          matching: find.byType(Column),
        ),
      );

      expect(columns, hasLength(2));

      for (final column in columns) {
        expect(column.crossAxisAlignment, CrossAxisAlignment.start);
        expect(column.mainAxisSize, MainAxisSize.max);
        expect(column.children, hasLength(3));
      }
    });
  });
}


