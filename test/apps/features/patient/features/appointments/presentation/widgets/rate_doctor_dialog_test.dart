
import 'package:doctor_hunt/apps/features/patient/features/appointments/presentation/widgets/rate_doctor_dialog.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget() {
    return TranslationProvider(
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  showDialog<Map<String, dynamic>>(
                    context: context,
                    builder: (_) => const RateDoctorDialog(),
                  );
                },
                child: const Text('Open dialog'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
  }

  group('RateDoctorDialog', () {
    testWidgets('displays dialog title and rating question', (tester) async {
      await openDialog(tester);

      final context = tester.element(find.byType(RateDoctorDialog));
      final t = Translations.of(context);

      expect(find.text(t.rateDoctor), findsOneWidget);
      expect(find.text(t.howWasYourExperience), findsOneWidget);
    });

    testWidgets('displays five stars with default rating of five',
        (tester) async {
      await openDialog(tester);

      expect(find.byType(IconButton), findsNWidgets(5));

      expect(find.byIcon(Icons.star), findsNWidgets(5));
      expect(find.byIcon(Icons.star_border), findsNothing);
    });

    testWidgets('updates selected rating when a star is tapped',
        (tester) async {
      await openDialog(tester);

      await tester.tap(find.byType(IconButton).at(1));
      await tester.pump();

      expect(find.byIcon(Icons.star), findsNWidgets(2));
      expect(find.byIcon(Icons.star_border), findsNWidgets(3));
    });

    testWidgets('displays optional comment field', (tester) async {
      await openDialog(tester);

      final context = tester.element(find.byType(RateDoctorDialog));
      final t = Translations.of(context);

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(t.commentOptional), findsOneWidget);

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.maxLines, 3);
      expect(textField.maxLength, 300);
    });

    testWidgets('closes dialog when cancel is tapped', (tester) async {
      await openDialog(tester);

      final context = tester.element(find.byType(RateDoctorDialog));
      final t = Translations.of(context);

      await tester.tap(find.text(t.cancel));
      await tester.pumpAndSettle();

      expect(find.byType(RateDoctorDialog), findsNothing);
    });

    testWidgets('returns default rating and empty comment on submit',
        (tester) async {
      Map<String, dynamic>? result;

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await showDialog<Map<String, dynamic>>(
                      context: context,
                      builder: (_) => const RateDoctorDialog(),
                    );
                  },
                  child: const Text('Open dialog'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(RateDoctorDialog));
      final t = Translations.of(context);

      await tester.tap(find.text(t.submitReview));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!['rating'], 5);
      expect(result!['comment'], '');
    });

    testWidgets('returns selected rating and trimmed comment on submit',
        (tester) async {
      Map<String, dynamic>? result;

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    result = await showDialog<Map<String, dynamic>>(
                      context: context,
                      builder: (_) => const RateDoctorDialog(),
                    );
                  },
                  child: const Text('Open dialog'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IconButton).at(2));
      await tester.pump();

      await tester.enterText(find.byType(TextField), '  Good doctor  ');

      final context = tester.element(find.byType(RateDoctorDialog));
      final t = Translations.of(context);

      await tester.tap(find.text(t.submitReview));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!['rating'], 3);
      expect(result!['comment'], 'Good doctor');
    });
  });
}
