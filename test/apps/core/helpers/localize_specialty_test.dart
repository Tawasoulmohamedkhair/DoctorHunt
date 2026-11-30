import 'package:doctor_hunt/apps/core/helper/specialty_localization.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('localizeSpecialty', () {
    testWidgets('returns translated name for each supported specialty', (
      tester,
    ) async {
      late BuildContext context;
      late Translations translations;

      await tester.pumpWidget(
        TranslationProvider(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (builderContext) {
                context = builderContext;
                translations = Translations.of(builderContext);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      final specialties = <String, String>{
        'General Surgery': translations.generalSurgery,
        'Internal Medicine': translations.internalMedicine,
        'Obstetrics and Gynecology': translations.obstetricsAndGynecology,
        'Orthopedics and Trauma': translations.orthopedicsAndTrauma,
        'Pediatrics': translations.pediatrics,
      };

      for (final entry in specialties.entries) {
        expect(
          localizeSpecialty(context, entry.key),
          entry.value,
          reason: 'Failed to localize ${entry.key}',
        );
      }
    });

    testWidgets('ignores leading and trailing whitespace', (tester) async {
      late BuildContext context;
      late Translations translations;

      await tester.pumpWidget(
        TranslationProvider(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (builderContext) {
                context = builderContext;
                translations = Translations.of(builderContext);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(
        localizeSpecialty(context, '  general surgery  '),
        translations.generalSurgery,
      );
    });

    testWidgets('ignores letter case', (tester) async {
      late BuildContext context;
      late Translations translations;

      await tester.pumpWidget(
        TranslationProvider(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (builderContext) {
                context = builderContext;
                translations = Translations.of(builderContext);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(
        localizeSpecialty(context, 'GENERAL SURGERY'),
        translations.generalSurgery,
      );
    });

    testWidgets('returns the original name for an unknown specialty', (
      tester,
    ) async {
      const specialtyName = 'Plastic Surgery';
      late BuildContext context;

      await tester.pumpWidget(
        TranslationProvider(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (builderContext) {
                context = builderContext;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(localizeSpecialty(context, specialtyName), specialtyName);
    });
  });
}
