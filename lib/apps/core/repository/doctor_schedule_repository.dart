import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorScheduleRepository {
  DoctorScheduleRepository(this.supabaseClient);

  final SupabaseClient supabaseClient;

  /// Loads published availability visible to the current patient
  /// for the selected doctor and month.
  Future<List<Map<String, dynamic>>> getDoctorAvailabilityForMonth({
    required String doctorId,
    required DateTime month,
  }) async {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);

    final response = await supabaseClient
        .from('doctor_availability')
        .select('''
          id,
          doctor_id,
          work_date,
          shift,
          start_time,
          end_time,
          slot_duration_minutes
        ''')
        .eq('doctor_id', doctorId)
        .gte('work_date', _formatDate(firstDay))
        .lte('work_date', _formatDate(lastDay))
        .order('work_date')
        .order('start_time');

    return (response as List)
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  /// Returns occupied appointment times for the given availability rows.
  Future<List<Map<String, dynamic>>> getBookedSlots(
    List<String> availabilityIds,
  ) async {
    if (availabilityIds.isEmpty) {
      return [];
    }

    final response = await supabaseClient.rpc(
      'get_doctor_slot_occupancy',
      params: {'p_availability_ids': availabilityIds},
    );

    return (response as List)
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
