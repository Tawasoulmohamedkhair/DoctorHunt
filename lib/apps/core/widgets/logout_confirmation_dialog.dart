import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:flutter/material.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';

class LogoutConfirmationDialog extends StatelessWidget {
  const LogoutConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(t.logout, style: context.regular14textSub),
      content: Text(t.confirmLogout, style: context.regular14textSub),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(t.cancel, style: context.regular14textSub),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(t.ok, style: context.regular14primary),
        ),
      ],
    );
  }
}
