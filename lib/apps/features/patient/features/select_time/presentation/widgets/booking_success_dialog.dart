import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/models/doctor_model.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BookingSuccessDialog extends StatelessWidget {
  const BookingSuccessDialog({
    super.key,
    required this.doctor,
    required this.date,
    required this.time,
    required this.fee,
    required this.onDone,
  });

  final DoctorModel doctor;
  final DateTime date;
  final String time;
  final num fee;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final locale = TranslationProvider.of(context).flutterLocale.languageCode;

    final formattedDate = DateFormat('dd MMM yyyy', locale).format(date);

    final formattedFee = locale == 'ar'
        ? '${fee.toStringAsFixed(3)} ر.ع.'
        : 'OMR ${fee.toStringAsFixed(3)}';

    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.r(20)),
      ),
      contentPadding: EdgeInsets.all(context.w(24)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle,
            color: AppColors.primary,
            size: context.r(64),
          ),

          SizedBox(height: context.h(20)),
          Text(
            doctor.fullName,
            textAlign: TextAlign.center,
            style: context.semiBoldPx16,
          ),
          SizedBox(height: context.h(12)),
          _DetailRow(label: t.date, value: formattedDate),
          SizedBox(height: context.h(10)),
          _DetailRow(label: t.time, value: time),
          SizedBox(height: context.h(10)),
          _DetailRow(label: t.fee, value: formattedFee),
          SizedBox(height: context.h(24)),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onDone,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
              ),
              child: Text(t.done),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.regularPx14.copyWith(color: Colors.grey),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.semiBoldPx14,
          ),
        ),
      ],
    );
  }
}
