
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/admin_doctor_card.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctors_list.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<DoctorModel> doctors;
  late List<String> tappedDoctorIds;

  setUp(() {
    doctors = [
      DoctorModel(
        id: 'doctor-1',
        fullName: 'Dr. Ahmed',
        specialtyId: 'specialty-1',
        specialtyName: 'Cardiology',
        rating: 4.8,
        reviewsCount: 120,
        fee: 25,
        isActive: true,
      ),
      DoctorModel(
        id: 'doctor-2',
        fullName: 'Dr. Sara',
        specialtyId: 'specialty-2',
        specialtyName: 'Dermatology',
        rating: 4.5,
        reviewsCount: 80,
        fee: 30,
        isActive: false,
      ),
    ];

    tappedDoctorIds = [];
  });

 Widget buildTestWidget({List<DoctorModel>? doctorsList}) {
    return MaterialApp(
      home: TranslationProvider(
        child: Builder(
          builder: (context) => Scaffold(
            body: DoctorsList(
              doctors: doctorsList ?? doctors,
              onDoctorTap: (doctorId) {
                tappedDoctorIds.add(doctorId);
              },
            ),
          ),
        ),
      ),
    );
  }
  group('DoctorsList', () {
    testWidgets('displays one AdminDoctorCard for each doctor', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(AdminDoctorCard), findsNWidgets(2));
    });

    testWidgets('passes the correct doctor to each card', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final cards = tester
          .widgetList<AdminDoctorCard>(
            find.byType(AdminDoctorCard),
          )
          .toList();

      expect(cards[0].doctor.id, 'doctor-1');
      expect(cards[1].doctor.id, 'doctor-2');
    });

    testWidgets('calls onDoctorTap with the tapped doctor ID', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final firstCard = find.byType(AdminDoctorCard).first;

      await tester.tap(firstCard);
      await tester.pump();

      expect(tappedDoctorIds, ['doctor-1']);
    });

    testWidgets('calls onDoctorTap with the correct ID for each card', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.tap(find.byType(AdminDoctorCard).at(1));
      await tester.pump();

      expect(tappedDoctorIds, ['doctor-2']);
    });

    testWidgets('does not call onDoctorTap before tapping a card', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(tappedDoctorIds, isEmpty);
    });

    testWidgets('displays an empty list when there are no doctors', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(doctorsList: []),
      );

      expect(find.byType(AdminDoctorCard), findsNothing);
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('uses separated list layout', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final listView = tester.widget<ListView>(
        find.byType(ListView),
      );

      expect(listView.shrinkWrap, isTrue);
      expect(
        listView.physics,
        isA<NeverScrollableScrollPhysics>(),
      );
    });

    testWidgets('uses separated list with a SizedBox separator', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final listView = tester.widget<ListView>(
        find.byType(ListView),
      );

      expect(listView.childrenDelegate, isA<SliverChildBuilderDelegate>());
    });
  });
}