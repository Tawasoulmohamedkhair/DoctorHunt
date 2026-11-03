import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MonthlyScheduleRepository {
  MonthlyScheduleRepository(this._client);

  final SupabaseClient _client;

  Future<List<MonthlyDoctorSchedule>> getMonthlySchedule({
    required DateTime month,
  }) async {
    final monthStart = DateTime(month.year, month.month, 1);
    final formattedMonth =
        '${monthStart.year.toString().padLeft(4, '0')}-'
        '${monthStart.month.toString().padLeft(2, '0')}-01';

    // Load all doctors, including doctors without a schedule.
    final doctorsResponse = await _client
        .from('doctors')
        .select('id, full_name, is_active')
        .order('full_name');

    final doctors = List<Map<String, dynamic>>.from(doctorsResponse);

    // Load non-archived schedules for the selected month.
    final schedulesResponse = await _client
        .from('doctor_schedules')
        .select('id, doctor_id, month_start, status, version')
        .eq('month_start', formattedMonth)
        .neq('status', 'archived')
        .order('version', ascending: false);

    final schedules = List<Map<String, dynamic>>.from(schedulesResponse);

    // Keep only the latest schedule version for each doctor.
    final latestSchedules = <String, Map<String, dynamic>>{};

    for (final schedule in schedules) {
      final doctorId = schedule['doctor_id'] as String;

      latestSchedules.putIfAbsent(doctorId, () => schedule);
    }

    // Load availability for the selected schedules in one query.
    final availabilityBySchedule = <String, List<Map<String, dynamic>>>{};

    final scheduleIds = latestSchedules.values
        .map((schedule) => schedule['id'] as String)
        .toList();

    if (scheduleIds.isNotEmpty) {
      final availabilityResponse = await _client
          .from('doctor_availability')
          .select(
            'id, schedule_id, doctor_id, medical_service_id, '
            'work_date, shift, start_time, end_time, '
            'slot_duration_minutes',
          )
          .inFilter('schedule_id', scheduleIds)
          .order('work_date');

      final availabilityRows = List<Map<String, dynamic>>.from(
        availabilityResponse,
      );

      for (final row in availabilityRows) {
        final scheduleId = row['schedule_id'] as String;

        availabilityBySchedule.putIfAbsent(scheduleId, () => []).add(row);
      }
    }

    // Return every doctor, even if no schedule exists for this month.
    return doctors.map((doctor) {
      final doctorId = doctor['id'] as String;
      final schedule = latestSchedules[doctorId];
      final scheduleId = schedule?['id'] as String?;

      return MonthlyDoctorSchedule(
        doctorId: doctorId,
        doctorName: doctor['full_name'] as String? ?? '',
        isActive: doctor['is_active'] as bool? ?? false,
        scheduleId: scheduleId,
        scheduleStatus: schedule?['status'] as String?,
        scheduleVersion: schedule?['version'] as int?,
        availability: scheduleId == null
            ? const []
            : List.unmodifiable(availabilityBySchedule[scheduleId] ?? const []),
      );
    }).toList();
  }
}
