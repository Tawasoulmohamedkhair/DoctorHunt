
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/appointment_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AppointmentInfo(
          icon: icon,
          label: label,
          value: value,
        ),
      ),
    );
  }

  group('AppointmentInfo', () {
    testWidgets('displays the label and value', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          icon: Icons.calendar_today,
          label: 'Date',
          value: '30 Oct 2026',
        ),
      );

      expect(find.text('Date'), findsOneWidget);
      expect(find.text('30 Oct 2026'), findsOneWidget);
    });

    testWidgets('displays the provided icon', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          icon: Icons.access_time,
          label: 'Time',
          value: '10:30 AM',
        ),
      );

      expect(find.byIcon(Icons.access_time), findsOneWidget);
    });

    testWidgets('uses the expected icon size and color', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          icon: Icons.calendar_today,
          label: 'Date',
          value: '30 Oct 2026',
        ),
      );

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.calendar_today),
      );

      expect(icon.size, 14);
      expect(icon.color, AppColors.primary);
    });

    testWidgets('uses the expected background color for the icon container', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          icon: Icons.calendar_today,
          label: 'Date',
          value: '30 Oct 2026',
        ),
      );

      final iconContainer = tester.widget<Container>(
        find.ancestor(
          of: find.byIcon(Icons.calendar_today),
          matching: find.byType(Container),
        ).first,
      );

      final decoration = iconContainer.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.surfaceMint);
      expect(decoration.borderRadius, BorderRadius.circular(6));
    });

    testWidgets('displays empty label and value when provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          icon: Icons.info_outline,
          label: '',
          value: '',
        ),
      );

      expect(find.text(''), findsNWidgets(2));
    });

    testWidgets('renders long label and value', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          icon: Icons.medical_services,
          label: 'Medical service',
          value: 'General consultation',
        ),
      );

      expect(find.text('Medical service'), findsOneWidget);
      expect(find.text('General consultation'), findsOneWidget);
    });
  });
}
