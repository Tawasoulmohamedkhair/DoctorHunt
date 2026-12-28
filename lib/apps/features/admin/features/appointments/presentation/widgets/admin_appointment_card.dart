import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/helper/specialty_localization.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/apps/features/admin/features/appointments/data/model/admin_appointment_details_model.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class AdminAppointmentCard extends StatelessWidget {
  const AdminAppointmentCard({
    required this.appointment,
    this.onCancel,
    this.onComplete,
    this.onViewDetails,
    super.key,
  });

  final AdminAppointmentDetailsModel appointment;
  final VoidCallback? onCancel;
  final VoidCallback? onComplete;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: context.h(14)),
      padding: EdgeInsets.all(context.r(12)),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(context.r(12)),
        border: Border.all(color: AppColors.lightgrey),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PatientHeader(appointment: appointment),
          SizedBox(height: context.h(12)),
          const Divider(height: 1, color: AppColors.lightGreys),
          SizedBox(height: context.h(12)),
          _AppointmentInfo(appointment: appointment),
          SizedBox(height: context.h(14)),
          _AppointmentActions(
            status: appointment.status,
            onCancel: onCancel,
            onComplete: onComplete,
            onViewDetails: onViewDetails,
          ),
        ],
      ),
    );
  }
}

class _PatientHeader extends StatelessWidget {
  const _PatientHeader({required this.appointment});

  final AdminAppointmentDetailsModel appointment;

  @override
  Widget build(BuildContext context) {
    final patient = appointment.patient;
    final doctor = appointment.doctor;

    return Row(
      children: [
        AppImage(
          imageUrl: patient.avatarUrl,
          width: context.r(48),
          height: context.r(48),
          shape: AppImageShape.circle,
          backgroundColor: AppColors.lightGreys,
          fallback: patient.avatarUrl == null || patient.avatarUrl!.isEmpty
              ? Icon(
                  Icons.person_outline,
                  color: AppColors.cyan,
                  size: context.r(25),
                )
              : const SizedBox.shrink(),
          showLoadingIndicator: false,
        ),
        SizedBox(width: context.w(10)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                patient.fullName.isEmpty ? t.patient : patient.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.semiBoldPx14.copyWith(fontSize: context.sp(14)),
              ),
              SizedBox(height: context.h(4)),
              // Text(
              //   '${doctor.fullName.isEmpty ? t.doctor : doctor.fullName} · '
              //   '${doctor.specialtyName.isEmpty ? t.specialty : localizeSpecialty(context, doctor.specialtyName)}',
              //   maxLines: 2,
              //   overflow: TextOverflow.ellipsis,
              //   style: context.medium12grey,
              // ),
              Text(
                doctor.fullName.isEmpty ? t.doctor : doctor.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.medium12grey,
              ),
              SizedBox(height: context.h(2)),
              Text(
                doctor.specialtyName.isEmpty
                    ? t.specialty
                    : localizeSpecialty(context, doctor.specialtyName),
                style: context.medium12grey,
              ),
            ],
          ),
        ),
        SizedBox(width: context.w(6)),
        _StatusBadge(status: appointment.status),
      ],
    );
  }
}

class _AppointmentInfo extends StatelessWidget {
  const _AppointmentInfo({required this.appointment});

  final AdminAppointmentDetailsModel appointment;

  @override
  Widget build(BuildContext context) {
    final workDate = appointment.availability.workDate ?? '';
    final appointmentTime = _formatTime(appointment.appointmentTime ?? '');
    final locale = TranslationProvider.of(context).flutterLocale.languageCode;
    final fee = appointment.feeAtBooking;

    final formattedFee = fee == null
        ? '—'
        : locale == 'ar'
        ? '${fee.toStringAsFixed(3)} ر.ع.'
        : 'OMR ${fee.toStringAsFixed(3)}';
    return Row(
      children: [
        Expanded(
          child: _InfoItem(
            icon: Icons.calendar_today_outlined,
            label: t.date,
            value: workDate,
          ),
        ),
        Expanded(
          child: _InfoItem(
            icon: Icons.access_time,
            label: t.time,
            value: appointmentTime,
          ),
        ),
        Expanded(
          child: _InfoItem(
            icon: Icons.payments_outlined,
            label: t.fee,
            value: formattedFee,
          ),
        ),
      ],
    );
  }
}

class _AppointmentActions extends StatelessWidget {
  const _AppointmentActions({
    required this.status,
    this.onCancel,
    this.onComplete,
    this.onViewDetails,
  });

  final String status;
  final VoidCallback? onCancel;
  final VoidCallback? onComplete;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    if (status != 'upcoming') {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onViewDetails,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.cyan,
            side: const BorderSide(color: AppColors.cyan),
            padding: EdgeInsets.symmetric(vertical: context.h(10)),
          ),
          child: Text(t.viewDetails),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.red,
              side: const BorderSide(color: AppColors.red),
              padding: EdgeInsets.symmetric(vertical: context.h(10)),
            ),
            child: Text(t.cancel),
          ),
        ),
        SizedBox(width: context.w(8)),
        Expanded(
          child: ElevatedButton(
            onPressed: onComplete,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.cyan,
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(vertical: context.h(10)),
            ),
            child: Text(t.complete),
          ),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: context.r(14), color: AppColors.grey),
            SizedBox(width: context.w(4)),
            Flexible(
              child: Text(
                label,
                style: context.bold14grey.copyWith(color: AppColors.grey),
              ),
            ),
          ],
        ),
        SizedBox(height: context.h(5)),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.medium14grey,
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'completed' => AppColors.cyan,
      'cancelled' => AppColors.red,
      _ => AppColors.cyan,
    };

    final label = switch (status) {
      'completed' => t.completed,
      'cancelled' => t.cancelled,
      _ => t.upcoming,
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(8),
        vertical: context.h(5),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(context.r(20)),
      ),
      child: Text(label, style: context.semiBoldPx10.copyWith(color: color)),
    );
  }
}

String _formatTime(String value) {
  final parts = value.split(':');

  return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : value;
}
