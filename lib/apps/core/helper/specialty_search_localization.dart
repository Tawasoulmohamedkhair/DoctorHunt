import 'package:doctor_hunt/i18n/strings.g.dart';

String localizeSpecialtyForSearch(String specialtyName) {
  return switch (specialtyName.trim().toLowerCase()) {
    'obstetrics and gynecology' => t.obstetricsAndGynecology,
    'general surgery' => t.generalSurgery,
    'orthopedics and trauma' => t.orthopedicsAndTrauma,
    'internal medicine' => t.internalMedicine,
    'pediatrics' => t.pediatrics,
    _ => specialtyName,
  };
}

bool matchesSpecialtySearch({
  required String specialtyName,
  required String query,
}) {
  final localizedName = localizeSpecialtyForSearch(specialtyName);

  return localizedName.trim().toLowerCase().contains(
    query.trim().toLowerCase(),
  );
}
