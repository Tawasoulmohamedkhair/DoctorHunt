import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/presentation/widgets/appointment_details_content.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AdminAppointmentDetailsModel createAppointment({
  String id = 'appointment-1',
  String status = 'upcoming',
  String? appointmentTime = '10:30:00',
  num? feeAtBooking = 25,
  String patientName = 'Mohamed Ali',
  String patientEmail = 'patient@example.com',
  String? patientAvatarUrl,
  String doctorName = 'Dr. Ahmed',
  String? doctorImageUrl,
  String specialtyName = 'Cardiology',
  String? serviceName = 'General Consultation',
  String? workDate = '2026-11-01',
  String? shift = 'morning',
  String? startTime = '09:00:00',
  String? endTime = '12:00:00',
}) {
  return AdminAppointmentDetailsModel(
    id: id,
    status: status,
    appointmentTime: appointmentTime,
    feeAtBooking: feeAtBooking,
    patient: PatientDetailsModel(
      fullName: patientName,
      email: patientEmail,
      phone: '123456789',
      avatarUrl: patientAvatarUrl,
    ),
    doctor: DoctorDetailsModel(
      fullName: doctorName,
      imageUrl: doctorImageUrl,
      specialtyName: specialtyName,
    ),
    availability: AppointmentAvailabilityModel(
      workDate: workDate,
      shift: shift,
      startTime: startTime,
      endTime: endTime,
    ),
    serviceName: serviceName,
  );
}

void main() {
  Widget buildTestWidget({AdminAppointmentDetailsModel? appointmentData}) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: AppointmentDetailsContent(
            appointment: appointmentData ?? createAppointment(),
          ),
        ),
      ),
    );
  }

  group('AppointmentDetailsContent', () {
    setUp(() {
      LocaleSettings.setLocale(AppLocale.en);
    });
    testWidgets('displays patient information', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Mohamed Ali'), findsOneWidget);
      expect(find.text('patient@example.com'), findsOneWidget);
    });

    testWidgets('displays doctor information', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Dr. Ahmed'), findsOneWidget);
      expect(find.text('Cardiology'), findsOneWidget);
    });

    testWidgets('displays medical service', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AppointmentDetailsContent)),
      );

      expect(find.text(t.medicalService), findsOneWidget);
      expect(find.text(t.generalConsultation), findsOneWidget);
    });

    testWidgets('displays appointment details', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final t = Translations.of(
        tester.element(find.byType(AppointmentDetailsContent)),
      );

      expect(find.text(t.date), findsOneWidget);
      expect(find.text('2026-11-01'), findsOneWidget);

      expect(find.text(t.time), findsOneWidget);
      expect(find.text('09:00'), findsOneWidget);

      expect(find.text(t.shift), findsOneWidget);
      expect(find.text(t.morning), findsOneWidget);
      expect(find.text(t.consultationFee), findsOneWidget);
      expect(find.text('OMR 25.000'), findsOneWidget);
      expect(find.text(t.status), findsOneWidget);
      expect(find.text(t.upcoming), findsOneWidget);
    });

    testWidgets('uses appointment time when start time is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(
            startTime: null,
            appointmentTime: '14:45:00',
          ),
        ),
      );

      expect(find.text('14:45'), findsOneWidget);
    });

    testWidgets('uses fallback values when optional data is missing', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(
            serviceName: null,
            workDate: null,
            startTime: null,
            appointmentTime: null,
            shift: null,
            feeAtBooking: null,
            status: '',
          ),
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AppointmentDetailsContent)),
      );

      expect(find.text(t.notAvailable), findsNWidgets(6));
    });

    testWidgets('displays fallback patient and doctor names', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(patientName: '', doctorName: ''),
        ),
      );

      final t = Translations.of(
        tester.element(find.byType(AppointmentDetailsContent)),
      );

      expect(find.text(t.unknownPatient), findsOneWidget);
      expect(find.text(t.unknownDoctor), findsOneWidget);
    });

    testWidgets('hides empty patient email', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(appointmentData: createAppointment(patientEmail: '')),
      );

      expect(find.text('patient@example.com'), findsNothing);
    });

    testWidgets('uses fallback icons when image URLs are missing', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(AppImage), findsNWidgets(2));
      expect(find.byIcon(Icons.person), findsNWidgets(2));
    });

    testWidgets('accepts valid HTTPS image URLs after trimming', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(
            patientAvatarUrl: '  https://example.com/patient.png  ',
            doctorImageUrl: 'https://example.com/doctor.png',
          ),
        ),
      );

      final images = tester
          .widgetList<AppImage>(find.byType(AppImage))
          .toList();

      expect(images, hasLength(2));
      expect(images[0].imageUrl, 'https://example.com/patient.png');
      expect(images[1].imageUrl, 'https://example.com/doctor.png');
    });

    testWidgets('rejects invalid image URLs', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          appointmentData: createAppointment(
            patientAvatarUrl: 'javascript:invalid',
            doctorImageUrl: 'invalid-url',
          ),
        ),
      );

      final images = tester
          .widgetList<AppImage>(find.byType(AppImage))
          .toList();

      expect(images, hasLength(2));
      expect(images[0].imageUrl, isNull);
      expect(images[1].imageUrl, isNull);
    });

    testWidgets('displays original time when time format is invalid', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(appointmentData: createAppointment(startTime: '10')),
      );

      expect(find.text('10'), findsOneWidget);
    });
  });
}
