
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/appointment_doctor_header.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget({
    required String doctorName,
    required String specialtyName,
    required String status,
    String? imageUrl,
  }) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: AppointmentDoctorHeader(
              doctorName: doctorName,
              specialtyName: specialtyName,
              status: status,
              imageUrl: imageUrl,
            ),
          ),
        ),
      ),
    );
  }

  group('AppointmentDoctorHeader', () {
    testWidgets('displays doctor name and specialty', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'upcoming',
        ),
      );

      expect(find.text('Dr. Ahmed'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('displays translated upcoming status', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'upcoming',
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AppointmentDoctorHeader)),
      );

      expect(find.text(t.upcoming), findsOneWidget);
    });

    testWidgets('displays translated completed status', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'completed',
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AppointmentDoctorHeader)),
      );

      expect(find.text(t.completed), findsOneWidget);
    });

    testWidgets('displays translated cancelled status', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'cancelled',
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AppointmentDoctorHeader)),
      );

      expect(find.text(t.cancelled), findsOneWidget);
    });

    testWidgets('displays unknown status as provided', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'pending_review',
        ),
      );

      expect(find.text('pending_review'), findsOneWidget);
    });

    testWidgets('uses fallback icon when image URL is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'upcoming',
        ),
      );

      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('uses expected status colors for completed status', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'completed',
        ),
      );

      final statusDot = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AppointmentDoctorHeader),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration as BoxDecoration).shape ==
                        BoxShape.circle,
              ),
            )
            .first,
      );

      final decoration = statusDot.decoration! as BoxDecoration;

      expect(decoration.color, const Color(0xFF4285F4));
    });

    testWidgets('uses expected status colors for cancelled status', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          doctorName: 'Dr. Ahmed',
          specialtyName: 'Cardiology',
          status: 'cancelled',
        ),
      );

      final statusDot = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AppointmentDoctorHeader),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Container &&
                    widget.decoration is BoxDecoration &&
                    (widget.decoration as BoxDecoration).shape ==
                        BoxShape.circle,
              ),
            )
            .first,
      );

      final decoration = statusDot.decoration! as BoxDecoration;

      expect(decoration.color, const Color(0xFFF15B5D));
    });
  });
}
