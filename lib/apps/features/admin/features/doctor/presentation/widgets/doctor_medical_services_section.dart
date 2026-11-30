import 'package:doctor_hunt/apps/core/extension/responsive_media_query.dart';
import 'package:doctor_hunt/apps/core/helper/medical_service_localization.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/data/models/medical_service_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/doctor/presentation/widgets/doctor_form_field_label.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class DoctorMedicalServicesSection extends StatelessWidget {
  const DoctorMedicalServicesSection({
    super.key,
    required this.services,
    required this.selectedServiceIds,
    required this.isLoading,
    required this.hasSelectedSpecialty,
    required this.enabled,
    required this.onServiceChanged,
  });

  final List<MedicalServiceModel> services;
  final List<String> selectedServiceIds;
  final bool isLoading;
  final bool hasSelectedSpecialty;
  final bool enabled;
  final ValueChanged<String> onServiceChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DoctorFormFieldLabel(label: t.medicalService),
        SizedBox(height: context.h(8)),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(context.w(12)),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.borderMuted),
            borderRadius: BorderRadius.circular(context.r(12)),
          ),
          child: _buildContent(context),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(color: AppColors.success),
        ),
      );
    }

    if (!hasSelectedSpecialty) {
      return Text(t.pleaseSelectSpecialtyFirst);
    }

    if (services.isEmpty) {
      return Text(t.noMedicalServicesAvailableForSpecialty);
    }

    return Column(
      children: services.map((service) {
        final isSelected = selectedServiceIds.contains(service.id);

        return Material(
          color: Colors.transparent,

          child: CheckboxListTile(
            value: isSelected,
            onChanged: enabled ? (_) => onServiceChanged(service.id) : null,
            title: Text(localizeMedicalService(context, service.name)),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
            activeColor: AppColors.success,
          ),
        );
      }).toList(),
    );
  }
}
