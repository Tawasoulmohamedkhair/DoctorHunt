import 'package:doctor_hunt/apps/core/helper/medical_service_localization.dart';
import 'package:doctor_hunt/apps/core/themes/app_colors.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class EditPublishedAvailabilityDialog extends StatefulWidget {
  const EditPublishedAvailabilityDialog({
    super.key,
    required this.date,
    required this.services,
    required this.availableShifts,
    required this.initialServiceId,
    required this.initialShift,
    required this.initialStartTime,
    required this.initialEndTime,
    required this.weekdayName,
    required this.shiftLabel,
    required this.formatTime,
    required this.onValidationError,
  });

  final DateTime date;
  final List<DoctorServiceModel> services;
  final List<ClinicOperatingHoursModel> availableShifts;

  final String initialServiceId;
  final String initialShift;
  final String initialStartTime;
  final String initialEndTime;

  final String Function(int weekday) weekdayName;
  final String Function(String shift) shiftLabel;
  final String Function(String time) formatTime;
  final void Function(String message) onValidationError;

  @override
  State<EditPublishedAvailabilityDialog> createState() =>
      _EditPublishedAvailabilityDialogState();
}

class _EditPublishedAvailabilityDialogState
    extends State<EditPublishedAvailabilityDialog> {
  late String selectedServiceId;
  late String selectedShift;

  late final TextEditingController startController;
  late final TextEditingController endController;

  @override
  void initState() {
    super.initState();

    selectedServiceId = widget.initialServiceId;
    selectedShift = widget.initialShift;

    startController = TextEditingController(text: widget.initialStartTime);

    endController = TextEditingController(text: widget.initialEndTime);
  }

  @override
  void dispose() {
    startController.dispose();
    endController.dispose();
    super.dispose();
  }

  String? _normalizeTime(String value) {
    final match = RegExp(r'^(\d{1,2}):([0-5]\d)$').firstMatch(value.trim());

    if (match == null) return null;

    final hour = int.tryParse(match.group(1)!);

    if (hour == null || hour > 23) {
      return null;
    }

    return '${hour.toString().padLeft(2, '0')}:'
        '${match.group(2)}';
  }

  ClinicOperatingHoursModel get _selectedShiftHours {
    return widget.availableShifts.firstWhere(
      (item) => item.shift == selectedShift,
    );
  }

  void _save() {
    final start = _normalizeTime(startController.text);
    final end = _normalizeTime(endController.text);

    if (start == null || end == null || start.compareTo(end) >= 0) {
      widget.onValidationError(t.invalidTimeRange);
      return;
    }

    final hours = _selectedShiftHours;

    final clinicStart = widget.formatTime(hours.startTime);
    final clinicEnd = widget.formatTime(hours.endTime);

    if (start.compareTo(clinicStart) < 0 || end.compareTo(clinicEnd) > 0) {
      widget.onValidationError(t.timesOutsideClinicHours);
      return;
    }

    Navigator.pop(context, {
      'medical_service_id': selectedServiceId,
      'shift': selectedShift,
      'start_time': start,
      'end_time': end,
    });
  }

  @override
  Widget build(BuildContext context) {
    final shiftHours = _selectedShiftHours;

    return AlertDialog(
      title: Text(
        t.editScheduleDay
            .replaceAll('{weekday}', widget.weekdayName(widget.date.weekday))
            .replaceAll('{day}', widget.date.day.toString()),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedServiceId,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.medicalService),
              items: widget.services.map((service) {
                return DropdownMenuItem<String>(
                  value: service.medicalServiceId,
                  child: Text(
                    localizeMedicalService(context, service.name),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedServiceId = value;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: selectedShift,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.shift),
              items: widget.availableShifts.map((item) {
                return DropdownMenuItem<String>(
                  value: item.shift,
                  child: Text(widget.shiftLabel(item.shift)),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedShift = value;
                });
              },
            ),
            const SizedBox(height: 12),
            Text(
              '${t.clinicHours}: '
              '${widget.formatTime(shiftHours.startTime)} – '
              '${widget.formatTime(shiftHours.endTime)}',
              style: context.regularPx12.copyWith(color: AppColors.black),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: startController,
              keyboardType: TextInputType.datetime,
              decoration: const InputDecoration(
                labelText: 'Start Time',
                hintText: '07:00',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: endController,
              keyboardType: TextInputType.datetime,
              decoration: const InputDecoration(
                labelText: 'End Time',
                hintText: '13:00',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.timeFormatHelp,
              style: context.regularPx11.copyWith(color: AppColors.black),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: Text(t.savechange)),
      ],
    );
  }
}
