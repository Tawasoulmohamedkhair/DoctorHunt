import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/core/helper/app_error_localization.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('localizeAppError', () {
    testWidgets('returns the correct translation for each error code', (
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

      final errors = <AppErrorCode, String>{
        AppErrorCode.network: translations.errorNetwork,
        AppErrorCode.timeout: translations.errorTimeout,
        AppErrorCode.authentication: translations.errorAuthentication,
        AppErrorCode.permission: translations.errorPermission,
        AppErrorCode.validation: translations.errorValidation,
        AppErrorCode.notFound: translations.errorNotFound,
        AppErrorCode.database: translations.errorDatabase,
        AppErrorCode.unexpected: translations.errorUnexpected,
      };

      for (final entry in errors.entries) {
        expect(
          localizeAppError(context, entry.key),
          entry.value,
          reason: 'Failed to localize ${entry.key}',
        );
      }
    });
  });
}
