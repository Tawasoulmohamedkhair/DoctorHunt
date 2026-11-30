
import 'package:doctor_hunt/apps/features/admin/features/profile/presentation/widgets/admin_profile_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController locationController;

  setUp(() {
    fullNameController = TextEditingController(
      text: 'Ahmed Mohamed',
    );
    emailController = TextEditingController(
      text: 'ahmed@example.com',
    );
    locationController = TextEditingController(
      text: 'Muscat, Oman',
    );
  });

  tearDown(() {
    fullNameController.dispose();
    emailController.dispose();
    locationController.dispose();
  });

  Widget buildTestWidget({
    VoidCallback? onLocationTap,
    bool locationReadOnly = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: AdminProfileFields(
            fullNameController: fullNameController,
            emailController: emailController,
            locationController: locationController,
            fullNameHint: 'Full name',
            emailHint: 'Email address',
            locationHint: 'Location',
            onLocationTap: onLocationTap,
            locationReadOnly: locationReadOnly,
          ),
        ),
      ),
    );
  }

  group('AdminProfileFields', () {
    testWidgets('displays all three profile fields', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(TextFormField), findsNWidgets(3));

      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
    });

    testWidgets('displays controller values in their fields', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Ahmed Mohamed'), findsOneWidget);
      expect(find.text('ahmed@example.com'), findsOneWidget);
      expect(find.text('Muscat, Oman'), findsOneWidget);
    });

    testWidgets('uses the correct controller for each field', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      ).toList();

      expect(fields[0].controller, same(fullNameController));
      expect(fields[1].controller, same(emailController));
      expect(fields[2].controller, same(locationController));
    });

testWidgets('sets email field as read only', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final fields = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .toList();

      expect(fields[1].readOnly, isTrue);
    });

    testWidgets('uses email keyboard type for email field', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final fields = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .toList();

      expect(fields[1].keyboardType, TextInputType.emailAddress);
    });

    testWidgets('allows editing full name field', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final fields = tester.widgetList<EditableText>(
        find.byType(EditableText),
      ).toList();

      expect(fields[0].readOnly, isFalse);
    });

    testWidgets('location field is editable by default', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final fields = tester.widgetList<EditableText>(
        find.byType(EditableText),
      ).toList();

      expect(fields[2].readOnly, isFalse);
    });

    testWidgets('location field becomes read only when configured', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(locationReadOnly: true),
      );

      final fields = tester.widgetList<EditableText>(
        find.byType(EditableText),
      ).toList();

      expect(fields[2].readOnly, isTrue);
    });

    testWidgets('displays location map button', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
    });

    testWidgets('calls onLocationTap when map button is tapped', (
      tester,
    ) async {
      var wasTapped = false;

      await tester.pumpWidget(
        buildTestWidget(
          onLocationTap: () {
            wasTapped = true;
          },
        ),
      );

      await tester.tap(find.byIcon(Icons.map_outlined));

      expect(wasTapped, isTrue);
    });

    testWidgets('does not throw when onLocationTap is null', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(
        find.byIcon(Icons.map_outlined),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.map_outlined));

      expect(tester.takeException(), isNull);
    });

    testWidgets('displays expected prefix icons', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.byIcon(Icons.email), findsOneWidget);
      expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    });
  });
}


