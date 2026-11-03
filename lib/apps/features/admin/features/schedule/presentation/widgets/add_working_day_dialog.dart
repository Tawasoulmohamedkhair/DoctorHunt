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
  final List<Map<String, dynamic>> services;
  final List<Map<String, dynamic>> availableShifts;

  final String Function(int weekday) weekdayName;
  final String Function(String shift) shiftLabel;
  final String Function(dynamic time) formatTime;

  @override
  State<AddWorkingDayDialog> createState() => _AddWorkingDayDialogState();
}

class _AddWorkingDayDialogState extends State<AddWorkingDayDialog> {
  late String selectedServiceId;
  late String selectedShift;

  @override
  void initState() {
    super.initState();

    selectedServiceId = widget.services.first['medical_service_id'].toString();

    selectedShift = widget.availableShifts.first['shift'].toString();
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
                final serviceData = service['medical_services'];

                final serviceName = serviceData is Map
                    ? serviceData['name']?.toString() ?? t.medicalService
                    : t.medicalService;

                return DropdownMenuItem<String>(
                  value: service['medical_service_id'].toString(),
                  child: Text(serviceName, overflow: TextOverflow.ellipsis),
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
                final shift = row['shift'].toString();

                return DropdownMenuItem<String>(
                  value: shift,
                  child: Text(
                    '${widget.shiftLabel(shift)} '
                    '(${widget.formatTime(row['start_time'])}–'
                    '${widget.formatTime(row['end_time'])})',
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
              (row) => row['shift'].toString() == selectedShift,
            );

            Navigator.pop(context, {
              'medical_service_id': selectedServiceId,
              'shift': selectedShift,
              'start_time': widget.formatTime(hours['start_time']),
              'end_time': widget.formatTime(hours['end_time']),
              'slot_duration_minutes': 30,
            });
          },
          child: Text(t.add),
        ),
      ],
    );
  }
}
