import 'package:doctor_hunt/apps/core/error/app_error.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/availability_model.dart';
import 'package:doctor_hunt/apps/features/admin/features/monthly_schedule/data/model/monthly_doctor_schedule.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MonthlyScheduleRepository {
  MonthlyScheduleRepository(this._client);

  final SupabaseClient _client;

  static const _doctorColumns = 'id, full_name, is_active';

  static const _scheduleColumns = 'id, doctor_id, month_start, status, version';

  static const _availabilityColumns =
      'id, schedule_id, doctor_id, medical_service_id, '
      'work_date, shift, start_time, end_time, '
      'slot_duration_minutes';

  /// Loads all doctors and their latest non-archived schedule
  /// for the specified month.
  ///
  /// Doctors without schedules are included in the result.
  Future<AppResult<List<MonthlyDoctorSchedule>>> getMonthlySchedule({
    required DateTime month,
  }) async {
    try {
      final monthStart = DateTime(month.year, month.month);
      final formattedMonth = _formatMonth(monthStart);

      final doctors = await _fetchDoctors();
      final schedules = await _fetchSchedules(formattedMonth);

      final latestSchedules = _getLatestSchedules(schedules);

      final availabilityBySchedule = await _fetchAvailability(latestSchedules);

      final result = _buildMonthlySchedule(
        doctors: doctors,
        latestSchedules: latestSchedules,
        availabilityBySchedule: availabilityBySchedule,
      );

      return AppSuccess<List<MonthlyDoctorSchedule>>(List.unmodifiable(result));
    } catch (error, stackTrace) {
      return AppError<List<MonthlyDoctorSchedule>>(
        mapAppFailure(error, stackTrace),
      );
    }
  }

  /// Formats the month as YYYY-MM-01 for the database date column.
  String _formatMonth(DateTime month) {
    final year = month.year.toString().padLeft(4, '0');
    final monthNumber = month.month.toString().padLeft(2, '0');

    return '$year-$monthNumber-01';
  }

  /// Fetches all doctors, including inactive doctors and doctors
  /// who do not have a schedule for the selected month.
  Future<List<Map<String, dynamic>>> _fetchDoctors() async {
    final response = await _client
        .from('doctors')
        .select(_doctorColumns)
        .order('full_name')
        .order('id');

    return List<Map<String, dynamic>>.from(response);
  }

  /// Fetches non-archived schedules for the selected month.
  ///
  /// Ordering by version selects the highest version first.
  /// The ID is used as a deterministic tie-breaker.
  Future<List<Map<String, dynamic>>> _fetchSchedules(
    String formattedMonth,
  ) async {
    final response = await _client
        .from('doctor_schedules')
        .select(_scheduleColumns)
        .eq('month_start', formattedMonth)
        .neq('status', 'archived')
        .order('version', ascending: false)
        .order('id', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  /// Keeps the highest available schedule version for each doctor.
  ///
  /// The schedules must already be ordered by version descending.
  Map<String, Map<String, dynamic>> _getLatestSchedules(
    List<Map<String, dynamic>> schedules,
  ) {
    final latestSchedules = <String, Map<String, dynamic>>{};

    for (final schedule in schedules) {
      final doctorId = schedule['doctor_id'] as String;

      latestSchedules.putIfAbsent(doctorId, () => schedule);
    }

    return latestSchedules;
  }

  /// Fetches availability for all selected schedules in one query.
  ///
  /// Returns an empty map when no schedules are available.
  Future<Map<String, List<AvailabilityModel>>> _fetchAvailability(
    Map<String, Map<String, dynamic>> latestSchedules,
  ) async {
    if (latestSchedules.isEmpty) {
      return const {};
    }

    final scheduleIds = latestSchedules.values
        .map((schedule) => schedule['id'] as String)
        .toList(growable: false);

    final response = await _client
        .from('doctor_availability')
        .select(_availabilityColumns)
        .inFilter('schedule_id', scheduleIds)
        .order('work_date')
        .order('start_time');

    final availabilityBySchedule = <String, List<AvailabilityModel>>{};

    for (final row in List<Map<String, dynamic>>.from(response)) {
      final availability = AvailabilityModel.fromJson(row);

      availabilityBySchedule
          .putIfAbsent(availability.scheduleId, () => <AvailabilityModel>[])
          .add(availability);
    }

    return availabilityBySchedule;
  }

  /// Combines doctor, schedule, and availability data.
  ///
  /// Every doctor is included, even when no schedule exists.
  List<MonthlyDoctorSchedule> _buildMonthlySchedule({
    required List<Map<String, dynamic>> doctors,
    required Map<String, Map<String, dynamic>> latestSchedules,
    required Map<String, List<AvailabilityModel>> availabilityBySchedule,
  }) {
    return doctors
        .map((doctor) {
          final doctorId = doctor['id'] as String;
          final schedule = latestSchedules[doctorId];

          final scheduleId = schedule?['id'] as String?;

          final availability = scheduleId == null
              ? const <AvailabilityModel>[]
              : List<AvailabilityModel>.unmodifiable(
                  availabilityBySchedule[scheduleId] ??
                      const <AvailabilityModel>[],
                );

          return MonthlyDoctorSchedule(
            doctorId: doctorId,
            doctorName: doctor['full_name'] as String? ?? '',
            isActive: doctor['is_active'] as bool? ?? false,
            scheduleId: scheduleId,
            scheduleStatus: schedule?['status'] as String?,
            scheduleVersion: schedule?['version'] as int?,
            availability: availability,
          );
        })
        .toList(growable: false);
  }
}
