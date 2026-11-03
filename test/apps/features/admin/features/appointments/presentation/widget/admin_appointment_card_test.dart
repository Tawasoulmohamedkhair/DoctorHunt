
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/widget/admin_appointment_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool cancelCalled = false;
  bool completeCalled = false;
  bool viewDetailsCalled = false;

  final appointment = <String, dynamic>{
    'id': 'appointment-1',
    'status': 'upcoming',
    'appointment_time': '10:30:00',
    'fee_at_booking': 25,
    'doctor_availability': {
      'work_date': '2026-11-01',
      'doctors': {
        'full_name': 'Dr. Ahmed',
        'specialties': {
          'name': 'Cardiology',
        },
      },
    },
    'patients': {
      'users': {
        'full_name': 'Mohamed Ali',
        'avatar_url': null,
      },
    },
  };

  Widget buildTestWidget({
    Map<String, dynamic>? appointmentData,
    VoidCallback? onCancel,
    VoidCallback? onComplete,
    VoidCallback? onViewDetails,
  }) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdminAppointmentCard(
              appointment: appointmentData ?? appointment,
              onCancel: onCancel,
              onComplete: onComplete,
              onViewDetails: onViewDetails,
            ),
          ),
        ),
      ),
    );
  }

  setUp(() {
    cancelCalled = false;
    completeCalled = false;
    viewDetailsCalled = false;
  });

  group('AdminAppointmentCard', () {
    testWidgets('displays patient and doctor information', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Mohamed Ali'), findsOneWidget);
      expect(find.textContaining('Dr. Ahmed'), findsOneWidget);
    });

    testWidgets('displays appointment date, time and fee', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.date), findsOneWidget);
      expect(find.text('2026-11-01'), findsOneWidget);

      expect(find.text(t.time), findsOneWidget);
      expect(find.text('10:30'), findsOneWidget);

      expect(find.text(t.fee), findsOneWidget);
      expect(find.text('\$25'), findsOneWidget);
    });

    testWidgets('displays upcoming status and action buttons', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.upcoming), findsOneWidget);
      expect(find.text(t.cancel), findsOneWidget);
      expect(find.text(t.complete), findsOneWidget);
      expect(find.text(t.viewDetails), findsNothing);
    });

    testWidgets('calls onCancel when cancel button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          onCancel: () => cancelCalled = true,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      await tester.tap(find.text(t.cancel));
      await tester.pump();

      expect(cancelCalled, isTrue);
    });

    testWidgets('calls onComplete when complete button is tapped', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          onComplete: () => completeCalled = true,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      await tester.tap(find.text(t.complete));
      await tester.pump();

      expect(completeCalled, isTrue);
    });

    testWidgets('displays completed status and view details button', (
      tester,
    ) async {
      final completedAppointment = {
        ...appointment,
        'status': 'completed',
      };

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: completedAppointment,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.completed), findsOneWidget);
      expect(find.text(t.viewDetails), findsOneWidget);
      expect(find.text(t.cancel), findsNothing);
      expect(find.text(t.complete), findsNothing);
    });

    testWidgets('displays cancelled status and view details button', (
      tester,
    ) async {
      final cancelledAppointment = {
        ...appointment,
        'status': 'cancelled',
      };

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: cancelledAppointment,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.cancelled), findsOneWidget);
      expect(find.text(t.viewDetails), findsOneWidget);
      expect(find.text(t.cancel), findsNothing);
      expect(find.text(t.complete), findsNothing);
    });

    testWidgets('calls onViewDetails when view details button is tapped', (
      tester,
    ) async {
      final completedAppointment = {
        ...appointment,
        'status': 'completed',
      };

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: completedAppointment,
          onViewDetails: () => viewDetailsCalled = true,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      await tester.tap(find.text(t.viewDetails));
      await tester.pump();

      expect(viewDetailsCalled, isTrue);
    });

    testWidgets('uses default status when status is null', (tester) async {
      final appointmentWithoutStatus = {
        ...appointment,
        'status': null,
      };

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: appointmentWithoutStatus,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.upcoming), findsOneWidget);
      expect(find.text(t.cancel), findsOneWidget);
      expect(find.text(t.complete), findsOneWidget);
    });

    testWidgets('displays fallback patient and doctor names', (
      tester,
    ) async {
      final appointmentWithoutNames = {
        ...appointment,
        'patients': null,
        'doctor_availability': null,
      };

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: appointmentWithoutNames,
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.patient), findsOneWidget);
      expect(find.textContaining(t.doctor), findsOneWidget);
      expect(find.textContaining(t.specialty), findsOneWidget);
    });

    testWidgets('uses fallback icon when patient avatar is null', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(AppImage), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('uses fallback icon when patient avatar is empty', (
      tester,
    ) async {
      final appointmentWithoutAvatar = {
        ...appointment,
        'patients': {
          'users': {
            'full_name': 'Mohamed Ali',
            'avatar_url': '',
          },
        },
      };

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: appointmentWithoutAvatar,
        ),
      );

      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('displays zero fee when fee is missing', (tester) async {
      final appointmentWithoutFee = {
        ...appointment,
      }..remove('fee_at_booking');

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: appointmentWithoutFee,
        ),
      );

      expect(find.text('\$0'), findsOneWidget);
    });

    testWidgets('displays original time when time format is invalid', (
      tester,
    ) async {
      final appointmentWithInvalidTime = {
        ...appointment,
        'appointment_time': '10',
      };

      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: appointmentWithInvalidTime,
        ),
      );

      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('uses white background for appointment card', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final cardFinder = find.descendant(
        of: find.byType(AdminAppointmentCard),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color == AppColors.white,
        ),
      );

      expect(cardFinder, findsOneWidget);

      final container = tester.widget<Container>(cardFinder);
      final decoration = container.decoration! as BoxDecoration;

      expect(decoration.color, AppColors.white);
    });
  });
}
