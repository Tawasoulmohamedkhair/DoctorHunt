import 'package:doctor_hunt/apps/core/helper/medical_service_localization.dart';
import 'package:doctor_hunt/apps/core/helper/specialty_localization.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/core/widgets/app_image.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

import '../../data/model/admin_appointment_details_model.dart';

class AppointmentDetailsContent extends StatelessWidget {
  const AppointmentDetailsContent({super.key, required this.appointment});

  final AdminAppointmentDetailsModel appointment;

  @override
  Widget build(BuildContext context) {
    String localizeShift(String? shift) {
      if (shift == null || shift.trim().isEmpty) {
        return t.notAvailable;
      }

      final normalized = shift.trim().toLowerCase();

      return switch (normalized) {
        'morning' => t.morning,
        'evening' => t.evening,
        _ => shift,
      };
    }

    String localizeStatus(String status) {
      if (status.trim().isEmpty) {
        return t.notAvailable;
      }

      return switch (status.trim().toLowerCase()) {
        'upcoming' => t.upcoming,
        'completed' => t.completed,
        'cancelled' => t.cancelled,
        _ => status,
      };
    }

    final locale = TranslationProvider.of(context).flutterLocale.languageCode;
    final fee = appointment.feeAtBooking;

    final formattedFee = fee == null
        ? t.notAvailable
        : locale == 'ar'
        ? '${fee.toStringAsFixed(3)} ر.ع.'
        : 'OMR ${fee.toStringAsFixed(3)}';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _InfoSection(
          title: t.patient,
          children: [
            _PersonHeader(
              imageUrl: appointment.patient.avatarUrl,
              name: appointment.patient.fullName.isEmpty
                  ? t.unknownPatient
                  : appointment.patient.fullName,
              subtitle: appointment.patient.email,
              imageSize: 64,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _InfoSection(
          title: t.doctor,
          children: [
            _PersonHeader(
              imageUrl: appointment.doctor.imageUrl,
              name: appointment.doctor.fullName.isEmpty
                  ? t.unknownDoctor
                  : appointment.doctor.fullName,
              subtitle: localizeSpecialty(
                context,
                appointment.doctor.specialtyName,
              ),
              imageSize: 56,
            ),
            const SizedBox(height: 12),
            _InfoRow(
              label: t.medicalService,
              value: appointment.serviceName?.isNotEmpty == true
                  ? localizeMedicalService(context, appointment.serviceName!)
                  : t.notAvailable,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _InfoSection(
          title: t.appointmentDetails,
          children: [
            _InfoRow(
              label: t.date,
              value: appointment.availability.workDate ?? t.notAvailable,
            ),
            _InfoRow(
              label: t.time,
              value: _formatTime(
                appointment.availability.startTime ??
                    appointment.appointmentTime ??
                    t.notAvailable,
              ),
            ),
            _InfoRow(
              label: t.shift,
              value: localizeShift(appointment.availability.shift),
            ),
            _InfoRow(label: t.consultationFee, value: formattedFee),
            _InfoRow(
              label: t.status,
              value: localizeStatus(appointment.status),
            ),
          ],
        ),
      ],
    );
  }

  String _formatTime(String value) {
    final parts = value.split(':');

    return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : value;
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: context.regular.copyWith(color: AppColors.grey),
            ),
          ),
          Expanded(child: Text(value, style: context.medium)),
        ],
      ),
    );
  }
}

class _PersonHeader extends StatelessWidget {
  const _PersonHeader({
    required this.imageUrl,
    required this.name,
    required this.subtitle,
    required this.imageSize,
  });

  final String? imageUrl;
  final String name;
  final String subtitle;
  final double imageSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';

    final validImageUrl =
        url.startsWith('https://') || url.startsWith('http://') ? url : null;

    return Row(
      children: [
        AppImage(
          imageUrl: validImageUrl,
          width: imageSize,
          height: imageSize,
          fit: BoxFit.cover,
          borderRadius: 12,
          backgroundColor: AppColors.lightGreys,
          fallback: Icon(
            Icons.person,
            size: imageSize * 0.55,
            color: AppColors.grey,
          ),
          showLoadingIndicator: false,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.semiBoldPx15,
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.regularPx12.copyWith(color: AppColors.grey),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
