import 'package:doctor_hunt/apps/core/helper/medical_service_localization.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/clinic_operating_hours_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/schedule/data/models/doctor_service_model.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/i18n/strings.g.dart';
import 'package:flutter/material.dart';

class AddWorkingDayDialog extends StatefulWidget {
  const AddWorkingDayDialog({
    super.key,
    required this.date,
    required this.services,
    required this.availableShifts,
    required this.weekdayName,
    required this.shiftLabel,
    required this.formatTime,
  });

  final DateTime date;
  final List<DoctorServiceModel> services;
  final List<ClinicOperatingHoursModel> availableShifts;

  final String Function(int weekday) weekdayName;
  final String Function(String shift) shiftLabel;
  final String Function(String time) formatTime;

  @override
  State<AddWorkingDayDialog> createState() => _AddWorkingDayDialogState();
}

class _AddWorkingDayDialogState extends State<AddWorkingDayDialog> {
  late String selectedServiceId;
  late String selectedShift;

  @override
  void initState() {
    super.initState();

    selectedServiceId = widget.services.first.medicalServiceId;
    selectedShift = widget.availableShifts.first.shift;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        t.addScheduleDay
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
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: selectedShift,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.shift),
              items: widget.availableShifts.map((row) {
                return DropdownMenuItem<String>(
                  value: row.shift,
                  child: Text(
                    '${widget.shiftLabel(row.shift)} '
                    '(${widget.formatTime(row.startTime)}–'
                    '${widget.formatTime(row.endTime)})',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedShift = value;
                });
              },
            ),
            const SizedBox(height: 16),
            Text(t.defaultClinicHoursForShift, style: context.regularPx12),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            final hours = widget.availableShifts.firstWhere(
              (row) => row.shift == selectedShift,
            );

            Navigator.pop(context, {
              'medical_service_id': selectedServiceId,
              'shift': selectedShift,
              'start_time': widget.formatTime(hours.startTime),
              'end_time': widget.formatTime(hours.endTime),
              'slot_duration_minutes': 30,
            });
          },
          child: Text(t.add),
        ),
      ],
    );
  }
}
