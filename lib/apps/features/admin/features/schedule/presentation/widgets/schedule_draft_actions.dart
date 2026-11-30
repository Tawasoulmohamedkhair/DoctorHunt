import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class ScheduleDraftActions extends StatelessWidget {
  const ScheduleDraftActions({
    super.key,
    required this.isSaving,
    required this.isPublishing,
    required this.isBusy,
    required this.canPublish,
    required this.hasUnsavedChanges,
    required this.onSave,
    required this.onPublish,
  });

  final bool isSaving;
  final bool isPublishing;
  final bool isBusy;
  final bool canPublish;
  final bool hasUnsavedChanges;

  final VoidCallback onSave;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: (isBusy || !hasUnsavedChanges) ? null : onSave,
                style: OutlinedButton.styleFrom(
                  disabledForegroundColor: AppColors.grey,
                  side: BorderSide(
                    color: (isBusy || !hasUnsavedChanges)
                        ? AppColors.grey
                        : AppColors.success,
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(t.saveDraft),
              ),
            ),

            SizedBox(width: context.w(12)),
            Expanded(
              child: ElevatedButton(
                onPressed: (isBusy || !canPublish) ? null : onPublish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.white,
                ),
                child: isPublishing
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : Text(t.publish),
              ),
            ),
          ],
        ),
        if (hasUnsavedChanges) ...[
          SizedBox(height: context.h(8)),
          Text(
            t.saveChangesBeforePublishing,
            textAlign: TextAlign.center,
            style: context.regularPx12.copyWith(color: AppColors.black),
          ),
        ],
      ],
    );
  }
}
