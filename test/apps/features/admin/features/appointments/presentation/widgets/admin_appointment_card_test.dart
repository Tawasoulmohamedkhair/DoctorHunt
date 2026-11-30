import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/widgets/admin_appointment_card.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AdminAppointmentDetailsModel createAppointment({
  String id = 'appointment-1',
  String status = 'upcoming',
  String? appointmentTime = '10:30:00',
  num? feeAtBooking = 25,
  String patientName = 'Mohamed Ali',
  String? patientAvatarUrl,
  String doctorName = 'Dr. Ahmed',
  String specialtyName = 'Cardiology',
  String? workDate = '2026-11-01',
}) {
  return AdminAppointmentDetailsModel(
    id: id,
    status: status,
    appointmentTime: appointmentTime,
    feeAtBooking: feeAtBooking,
    patient: PatientDetailsModel(
      fullName: patientName,
      email: 'patient@example.com',
      phone: '123456789',
      avatarUrl: patientAvatarUrl,
    ),
    doctor: DoctorDetailsModel(
      fullName: doctorName,
      specialtyName: specialtyName,
    ),
    availability: AppointmentAvailabilityModel(
      workDate: workDate,
      shift: 'morning',
      startTime: '09:00:00',
      endTime: '12:00:00',
    ),
  );
}

void main() {
  bool cancelCalled = false;
  bool completeCalled = false;
  bool viewDetailsCalled = false;

  final appointment = createAppointment();

  Widget buildTestWidget({
    AdminAppointmentDetailsModel? appointmentData,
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
    LocaleSettings.setLocale(AppLocale.en);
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
      expect(find.text('OMR 25.000'), findsOneWidget);
    });

    testWidgets('displays upcoming status and action buttons', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.upcoming), findsOneWidget);
      expect(find.text(t.cancel), findsOneWidget);
      expect(find.text(t.complete), findsOneWidget);
      expect(find.text(t.viewDetails), findsNothing);
    });

    testWidgets('calls onCancel when cancel button is tapped', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(onCancel: () => cancelCalled = true),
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
        buildTestWidget(onComplete: () => completeCalled = true),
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
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(status: 'completed'),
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
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(status: 'cancelled'),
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
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(status: 'completed'),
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

    testWidgets('uses upcoming status for an unknown status', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(appointmentData: createAppointment(status: 'unknown')),
      );

      final t = Translations.of(
        tester.element(find.byType(AdminAppointmentCard)),
      );

      expect(find.text(t.upcoming), findsOneWidget);
      expect(find.text(t.viewDetails), findsOneWidget);
      expect(find.text(t.cancel), findsNothing);
      expect(find.text(t.complete), findsNothing);
    });

    testWidgets('displays fallback patient and doctor names', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(
            patientName: '',
            doctorName: '',
            specialtyName: '',
          ),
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
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(patientAvatarUrl: ''),
        ),
      );

      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('displays fallback when fee is missing', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(appointmentData: createAppointment(feeAtBooking: null)),
      );

      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('displays original time when time format is invalid', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(appointmentTime: '10'),
        ),
      );

      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('uses white background for appointment card', (tester) async {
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
