
import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_form_field_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({String label = 'Doctor Name'}) {
    return MaterialApp(
      home: Scaffold(
        body: DoctorFormFieldLabel(label: label),
      ),
    );
  }

  group('DoctorFormFieldLabel', () {
    testWidgets('displays the provided label', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Doctor Name'), findsOneWidget);
    });

    testWidgets('displays custom label correctly', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(label: 'Specialty'),
      );

      expect(find.text('Specialty'), findsOneWidget);
    });

    testWidgets('renders a Text widget', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('uses the expected text color', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final textWidget = tester.widget<Text>(
        find.text('Doctor Name'),
      );

      expect(
        textWidget.style?.color,
        AppColors.textMuted,
      );
    });

    testWidgets('uses the expected responsive font size', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(
        find.byType(DoctorFormFieldLabel),
      );

      final textWidget = tester.widget<Text>(
        find.text('Doctor Name'),
      );

      expect(
        textWidget.style?.fontSize,
        context.sp(11),
      );
    });

    testWidgets('uses the expected letter spacing', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final context = tester.element(
        find.byType(DoctorFormFieldLabel),
      );

      final textWidget = tester.widget<Text>(
        find.text('Doctor Name'),
      );

      expect(
        textWidget.style?.letterSpacing,
        context.sp(0.6),
      );
    });

    testWidgets('does not display unexpected text', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Specialty'), findsNothing);
    });

    testWidgets('supports an empty label', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(label: ''),
      );

      expect(find.byType(DoctorFormFieldLabel), findsOneWidget);
      expect(find.text(''), findsOneWidget);
    });
  });
}
