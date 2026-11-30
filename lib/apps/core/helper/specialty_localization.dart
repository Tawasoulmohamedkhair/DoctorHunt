import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';

String localizeSpecialty(BuildContext context, String specialtyName) {
  final translations = Translations.of(context);

  return switch (specialtyName.trim().toLowerCase()) {
    'obstetrics and gynecology' => translations.obstetricsAndGynecology,
    'general surgery' => translations.generalSurgery,
  'orthopedics and trauma' => translations.orthopedicsAndTrauma,
    'internal medicine' => translations.internalMedicine,
    'pediatrics' => translations.pediatrics,
    _ => specialtyName,
  };
}
