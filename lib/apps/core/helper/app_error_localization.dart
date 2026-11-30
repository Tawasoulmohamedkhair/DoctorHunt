import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';

String localizeAppError(BuildContext context, AppErrorCode code) {
  final translations = Translations.of(context);

  return switch (code) {
    AppErrorCode.network => translations.errorNetwork,
    AppErrorCode.timeout => translations.errorTimeout,
    AppErrorCode.authentication => translations.errorAuthentication,
    AppErrorCode.permission => translations.errorPermission,
    AppErrorCode.validation => translations.errorValidation,
    AppErrorCode.notFound => translations.errorNotFound,
    AppErrorCode.database => translations.errorDatabase,
    AppErrorCode.unexpected => translations.errorUnexpected,
  };
}
