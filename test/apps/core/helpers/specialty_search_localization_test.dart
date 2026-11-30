import 'package:doctor_hunt/apps/core/helper/specialty_search_localization.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('localizeSpecialtyForSearch', () {
    test('returns translated name for each supported specialty', () {
      final specialties = <String, String>{
        'General Surgery': t.generalSurgery,
        'Internal Medicine': t.internalMedicine,
        'Obstetrics and Gynecology': t.obstetricsAndGynecology,
        'Orthopedics and Trauma': t.orthopedicsAndTrauma,
        'Pediatrics': t.pediatrics,
      };

      for (final entry in specialties.entries) {
        expect(
          localizeSpecialtyForSearch(entry.key),
          entry.value,
          reason: 'Failed to localize ${entry.key}',
        );
      }
    });

    test('ignores leading and trailing whitespace', () {
      expect(
        localizeSpecialtyForSearch('  general surgery  '),
        t.generalSurgery,
      );
    });

    test('ignores letter case', () {
      expect(localizeSpecialtyForSearch('GENERAL SURGERY'), t.generalSurgery);
    });

    test('returns original name for unknown specialty', () {
      const specialtyName = 'Plastic Surgery';

      expect(localizeSpecialtyForSearch(specialtyName), specialtyName);
    });
  });

  group('matchesSpecialtySearch', () {
    test('matches specialty using its localized name', () {
      expect(
        matchesSpecialtySearch(
          specialtyName: 'Internal Medicine',
          query: t.internalMedicine,
        ),
        isTrue,
      );
    });

    test('matches partial localized specialty name', () {
      final localizedName = t.generalSurgery;

      expect(
        matchesSpecialtySearch(
          specialtyName: 'General Surgery',
          query: localizedName.substring(0, 2),
        ),
        isTrue,
      );
    });

    test('ignores leading and trailing whitespace in query', () {
      expect(
        matchesSpecialtySearch(
          specialtyName: 'General Surgery',
          query: '  ${t.generalSurgery}  ',
        ),
        isTrue,
      );
    });

    test('matches unknown specialty using original name', () {
      expect(
        matchesSpecialtySearch(
          specialtyName: 'Plastic Surgery',
          query: 'Plastic',
        ),
        isTrue,
      );
    });

    test('returns false when specialty does not match query', () {
      expect(
        matchesSpecialtySearch(
          specialtyName: 'General Surgery',
          query: 'Pediatrics',
        ),
        isFalse,
      );
    });

    test('returns true when query is empty', () {
      expect(
        matchesSpecialtySearch(specialtyName: 'General Surgery', query: ''),
        isTrue,
      );
    });
  });
}
